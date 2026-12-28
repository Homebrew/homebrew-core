class Oxlint < Formula
  desc "High-performance linter for JavaScript and TypeScript written in Rust"
  homepage "https://oxc.rs/"
  url "https://github.com/oxc-project/oxc/archive/refs/tags/oxlint_v1.100.0.tar.gz"
  sha256 "d135cbb048447029b5e7520d41e2ea398bb8527cdfd0b0272d1ab4410fb186a3"
  license "MIT"
  head "https://github.com/oxc-project/oxc.git", branch: "main"

  livecheck do
    url :stable
    regex(/^oxlint_v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b976bafccd4a1356c9310c323fa139c39a157fc767f7422ea24740a9b507d775"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d556cd001f744e61753e33a38cc2a1d0e3f0ab173f0f458a10c460fdb7f3a833"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc3be02ca2523a952380dc5b0ef2c7a492c9268b531c9eb6aaf8e81141a2c717"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "87bab224e7a2c513d1c1ab72600869b61b875179da503959dfeb8400f729b717"
    sha256 cellar: :any,                 arm64_linux:       "bfac3f699b4d0a3779a46218e30fa05d4420a82a14993f0ce9e886be2ed24f72"
    sha256 cellar: :any,                 x86_64_linux:      "238822bf2cf043adf03853ca1df51773c54fa476fad478e90969f1fc533f5acd"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/oxlint")
  end

  test do
    (testpath/"test.js").write "const x = 1;"
    output = shell_output("#{bin}/oxlint test.js 2>&1")
    assert_match "Variable 'x' is declared but never used", output

    assert_match version.to_s, shell_output("#{bin}/oxlint --version")
  end
end
