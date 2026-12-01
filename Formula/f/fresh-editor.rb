class FreshEditor < Formula
  desc "Text editor for your terminal: easy, powerful and fast"
  homepage "https://sinelaw.github.io/fresh/"
  url "https://github.com/sinelaw/fresh/archive/refs/tags/v0.5.10.tar.gz"
  sha256 "00b3d9e9c46c90585c325d49e15251eb27d75cf21d435abb8b46c99882efb956"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "2462848e97dcb103ad575a776d7a089d9370106b79b88e3eb8a82cd8c375efb5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55d672bf4fa7a404fa4ae3de36379b60006f70a15a14c4b9838c5c6cb70888fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "af66767333d2a7b671430dda71ad0cb9e520bfd95f542236d620da228274fbc3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4fdc32304e3ff9bee5d94be61ce3170a9eff0e2ed82a2f6fa87acccc7f72e24"
    sha256 cellar: :any,                 arm64_linux:       "8929d4f6ee72ae1f4584cfe348a7825d7925d6f0560b4fa4ecf9cd913fbdf674"
    sha256 cellar: :any,                 x86_64_linux:      "c0981826ae1d960b6f6884a785dc0e5d7b2b34a4aa3257671f1feb5a57907f49"
  end

  depends_on "rust" => :build

  uses_from_macos "llvm" => :build # for libclang to build rquickjs-sys

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/fresh-editor")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fresh --version")
    assert_equal "high-contrast", JSON.parse(shell_output("#{bin}/fresh --dump-config"))["theme"]
  end
end
