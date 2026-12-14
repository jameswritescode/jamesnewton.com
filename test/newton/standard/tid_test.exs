defmodule Newton.Standard.TIDTest do
  use ExUnit.Case, async: true

  alias Newton.Standard.TID

  @tid_syntax ~r/^[234567abcdefghij][234567abcdefghijklmnopqrstuvwxyz]{12}$/

  test "generates a syntactically valid TID" do
    assert TID.generate() =~ @tid_syntax
  end

  test "encodes a datetime's microseconds into the timestamp bits" do
    tid = TID.from_datetime(~U[2026-10-30 07:17:22.123456Z])

    assert tid =~ @tid_syntax
    assert TID.timestamp(tid) == ~U[2026-10-30 07:17:22.123456Z]
  end

  test "TIDs sort lexically in time order" do
    earlier = TID.from_datetime(~U[2015-01-01 00:00:00Z])
    later = TID.from_datetime(~U[2026-01-01 00:00:00Z])

    assert earlier < later
  end

  test "TIDs for the same instant differ by clock id" do
    at = ~U[2026-10-30 07:17:22Z]
    tids = for _ <- 1..50, do: TID.from_datetime(at)

    assert tids |> Enum.uniq() |> length() > 1
  end
end
