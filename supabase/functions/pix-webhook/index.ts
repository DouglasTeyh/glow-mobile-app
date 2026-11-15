// Supabase Edge Function: pix-webhook
// Recebe confirmação de liquidação Pix do PSP e efetiva a reserva na agenda.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.45.0';

Deno.serve(async (req: Request) => {
  try {
    const body = await req.json();
    const pixList = Array.isArray(body?.pix) ? body.pix : [body];

    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    const confirmedTxids: string[] = [];

    for (const item of pixList) {
      const txid = item?.txid;
      if (!txid || typeof txid !== 'string') continue;

      const { error } = await supabase
        .from('bookings')
        .update({
          status: 'confirmed',
          updated_at: new Date().toISOString(),
        })
        .eq('pix_txid', txid);

      if (!error) {
        confirmedTxids.push(txid);
      }
    }

    return new Response(
      JSON.stringify({
        received: true,
        confirmed_txids: confirmedTxids,
      }),
      { status: 200, headers: { 'Content-Type': 'application/json' } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ error: String(err) }),
      { status: 500, headers: { 'Content-Type': 'application/json' } },
    );
  }
});

