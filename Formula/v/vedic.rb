class Vedic < Formula
  desc "Simple Sanskrit programming language"
  homepage "https://vedic-lang.github.io/"
  url "https://github.com/vedic-lang/vedic/archive/refs/tags/v3.1.2.tar.gz"
  sha256 "44172b0e441d890ec5dbc699b4e929f13db411d61f88734ddcb16e1dbfe51d84"
  license "MIT"
  head "https://github.com/vedic-lang/vedic.git", branch: "main"

  bottle do
    manifest_sha256 "99919b80ca1cc691b3c8bb6f7a0bd860d3f934bdfbc3f6a0be6b3536a990e9f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c97a6eb26e040e50f9a2ce7ddcd20e67e257c56728f93e2001ca054919d65ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5946d33631bf0158717f76491ba082e4233f1ce945de16dfcd55d38ee7d2234e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9b5220107ff1a8914535f23d2b8bb0ae00b760b1f8dd44299ab2eacfdeb21311"
    sha256 cellar: :any,                 arm64_linux:       "435d97f5b04c64a165c772ff1c726df60dc5b38fba3287b2c549b5405e3de5db"
    sha256 cellar: :any,                 x86_64_linux:      "fe5c371ebaac0da900b3011993d7fd3fc3b93ff2541ec75b4d8096d84c9e47f9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
  end

  test do
    # hello world in vedic
    (testpath/"hello.ved").write <<~EOS
      वद("नमस्ते विश्व!");
    EOS
    assert_match "नमस्ते विश्व!", shell_output("#{bin}/vedic hello.ved")

    assert_match version.to_s, shell_output("#{bin}/vedic --version")
  end
end
