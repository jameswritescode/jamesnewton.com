defmodule Newton.Standard.TID do
  @moduledoc """
  AT Protocol timestamp identifiers: 53 bits of microseconds since the Unix
  epoch plus a 10-bit clock id, base32-sortable encoded into 13 characters.
  The standard.site lexicons require TIDs as record keys.
  """
  import Bitwise

  @alphabet ~c"234567abcdefghijklmnopqrstuvwxyz"
  @length 13

  @spec generate() :: String.t()
  def generate, do: from_datetime(DateTime.utc_now())

  @spec from_datetime(DateTime.t()) :: String.t()
  def from_datetime(%DateTime{} = at) do
    micros = DateTime.to_unix(at, :microsecond)
    encode(micros <<< 10 ||| :rand.uniform(1024) - 1)
  end

  @spec timestamp(String.t()) :: DateTime.t()
  def timestamp(tid) when byte_size(tid) == @length do
    tid
    |> decode()
    |> bsr(10)
    |> DateTime.from_unix!(:microsecond)
  end

  defp encode(int) do
    for shift <- (@length - 1)..0//-1, into: "" do
      <<Enum.at(@alphabet, int >>> (shift * 5) &&& 31)>>
    end
  end

  defp decode(tid) do
    for <<char <- tid>>, reduce: 0 do
      acc -> acc <<< 5 ||| Enum.find_index(@alphabet, &(&1 == char))
    end
  end
end
