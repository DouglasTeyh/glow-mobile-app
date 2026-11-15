// Supabase Edge Function: create-pix-charge
// Gera cobrança Pix dinâmica (20% de sinal anti-no-show) no padrão EMV BRCode.

import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.45.0';

function buildEmvField(id: string, value: string): string {
  const len = value.length.toString().padStart(2, '0');
  return `${id}${len}${value}`;
}

function computeCrc16(payload: string): string {
  let crc = 0xffff;
  for (let i = 0; i < payload.length; i++) {
    crc ^= payload.charCodeAt(i) << 8;
    for (let bit = 0; bit < 8; bit++) {
      if ((crc & 0x8000) !== 0) {
        crc = ((crc << 1) ^ 0x1021) & 0xffff;
      } else {
        crc = (crc << 1) & 0xffff;
      }
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, '0');
}

export function generatePixBrCode(params: {
  pixKey: string;
  merchantName: string;
  merchantCity: string;
  amountCents: number;
  txid: string;
}): string {
  const gui = buildEmvField('00', 'br.gov.bcb.pix');
  const key = buildEmvField('01', params.pixKey);
  const merchantAccount = buildEmvField('26', `${gui}${key}`);
  const amountStr = (params.amountCents / 100).toFixed(2);
  const cleanName = params.merchantName.substring(0, 25).toUpperCase();
  const cleanCity = params.merchantCity.substring(0, 15).toUpperCase();
  const additionalData = buildEmvField('62', buildEmvField('05', params.txid));

  const body =
    buildEmvField('00', '01') +
    merchantAccount +
    buildEmvField('52', '0000') +
    buildEmvField('53', '986') +
    buildEmvField('54', amountStr) +
    buildEmvField('58', 'BR') +
    buildEmvField('59', cleanName) +
    buildEmvField('60', cleanCity) +
    additionalData +
    '6304';

  return `${body}${computeCrc16(body)}`;
}

Deno.serve(async (req: Request) => {
  try {
    const { booking_id } = await req.json();
    if (!booking_id || typeof booking_id !== 'string') {
      return new Response(
        JSON.stringify({ error: 'booking_id é obrigatório.' }),
        { status: 400, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    const { data: booking, error } = await supabase
      .from('bookings')
      .select('id, total_cents, deposit_cents, establishment_id')
      .eq('id', booking_id)
      .single();

    if (error || !booking) {
      return new Response(
        JSON.stringify({ error: 'Reserva não encontrada.' }),
        { status: 404, headers: { 'Content-Type': 'application/json' } },
      );
    }

    const amountCents =
      booking.deposit_cents ?? Math.floor((booking.total_cents * 20) / 100);
    const txid = `GLOW${booking_id.replace(/[^a-zA-Z0-9]/g, '').substring(0, 16).toUpperCase()}`;
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000).toISOString();

    const brCode = generatePixBrCode({
      pixKey: 'pix@glow.app.br',
      merchantName: 'STUDIO NOIR BELEZA',
      merchantCity: 'PALMARES',
      amountCents,
      txid,
    });

    await supabase
      .from('bookings')
      .update({ pix_txid: txid, pix_payload: brCode })
      .eq('id', booking_id);

    return new Response(
      JSON.stringify({
        booking_id,
        txid,
        copy_paste: brCode,
        qr_payload: brCode,
        amount_cents: amountCents,
        expires_at: expiresAt,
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

