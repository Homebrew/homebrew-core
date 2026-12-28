class Bashunit < Formula
  desc "Simple testing library for bash scripts"
  homepage "https://bashunit.typeddevs.com"
  url "https://github.com/TypedDevs/bashunit/releases/download/0.54.0/bashunit"
  sha256 "54e0eb27f45a8d5feb694f3479dc67a227a7432d8bf1dba92c3abbfb14e9756f"
  license "MIT"

  bottle do
    manifest_sha256 "b7e02f5638dee20db5383a5c9de22a15b17a091ed53aaaa2e0e406d359b5398d"
    sha256 cellar: :any_skip_relocation, all: "e42177411586dc6e14df4d66d82c75ac772d0e3e2ef06a809444882abe01213a"
  end

  deny_network_access!

  def install
    bin.install "bashunit"
  end

  test do
    (testpath/"test.sh").write <<~SHELL
      function test_addition() {
        local result
        result="$((2 + 2))"

        assert_equals "4" "$result"
      }
    SHELL
    assert "addition", shell_output("#{bin}/bashunit test.sh")

    assert_match version.to_s, shell_output("#{bin}/bashunit --version")
  end
end
