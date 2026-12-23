class Bashunit < Formula
  desc "Simple testing library for bash scripts"
  homepage "https://bashunit.typeddevs.com"
  url "https://github.com/TypedDevs/bashunit/releases/download/0.54.0/bashunit"
  sha256 "54e0eb27f45a8d5feb694f3479dc67a227a7432d8bf1dba92c3abbfb14e9756f"
  license "MIT"

  bottle do
    manifest_sha256 "e0afef508e23ee5125c836e0d097418e8f29d9a3e31e7a148a54969046082547"
    sha256 cellar: :any_skip_relocation, all: "a148cf32b76ca43de82060970edc752ca54491157c51425f630fc2dc08ba3298"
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
