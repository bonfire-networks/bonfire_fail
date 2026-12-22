defmodule Bonfire.FailTest do
  use ExUnit.Case, async: true

  # bucket this into the backend CI leg: bare `ExUnit.Case` skips the tag the extension case templates apply, so without it this also runs in the federation job catch-all
  @moduletag :backend

  test "fail/1 with an arbitrary string that has no matching atom returns status 500" do
    result = Bonfire.Fail.fail("a_totally_unique_string_qwerty_987_no_atom")
    assert %Bonfire.Fail{status: 500} = result
  end

  test "Plug.Exception.status/1 falls back to 500 when the Fail has no status" do
    assert Plug.Exception.status(%Bonfire.Fail{status: nil}) == 500
  end

  test "Plug.Exception.status/1 passes an integer status through" do
    assert Plug.Exception.status(%Bonfire.Fail{status: 404}) == 404
  end

  test "fail/1 with a known error atom returns the correct status" do
    assert %Bonfire.Fail{status: 404, code: :not_found} = Bonfire.Fail.fail(:not_found)
  end

  test "the not found message is \"Not Found\" with nothing to name" do
    assert %Bonfire.Fail{message: "Not Found"} = Bonfire.Fail.fail(:not_found)
  end

  test "the not found message names what is given" do
    assert %Bonfire.Fail{message: "Provider X Not Found"} =
             Bonfire.Fail.fail(:not_found, "Provider X")
  end

  test "fail/1 with an {:error, string} tuple that has no matching atom returns status 500" do
    result = Bonfire.Fail.fail({:error, "not permitted to follow this group_xyz_no_atom"})
    assert %Bonfire.Fail{status: 500} = result
  end
end
