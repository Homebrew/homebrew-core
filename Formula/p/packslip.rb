class Packslip < Formula
  desc "Signed release manifest for vendor binaries"
  homepage "https://packslip.dev"
  url "https://github.com/jdx/packslip/archive/refs/tags/v1.12.1.tar.gz"
  sha256 "1fdbb05d06812701404838041239e3525fc862f16a83b99582b873fc7865784f"
  license "MIT"
  head "https://github.com/jdx/packslip.git", branch: "main"

  bottle do
    manifest_sha256 "ed212183409ee418f5f05da7860b42e59aea5c0b4ce53446a3f9badc17fe0412"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "690093734b65a5fed7dd3050c6a6ffbc732a673efed661964f660f0bca894e2f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a9b88957482acfcc7d4a923e1293999347b61ae2b913e6fe76b447ec4f12deb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d5825a1841ea46039886ba481f4a63571839444caddb043091a2080223c9b66"
    sha256 cellar: :any,                 arm64_linux:       "73b7b8d167fbdf2597482f80d2641f2a3fc4dd4a9f4d6b489a8fe5b63db4e6ef"
    sha256 cellar: :any,                 x86_64_linux:      "e5855358698100a1cd9397530c0be06707e67a73dd9020652d3ba40bf5c702ca"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"packslip", "completion")
    man1.install "packslip.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/packslip --version")

    system bin/"packslip", "keygen", "--out", "brew.key"
    (testpath/"brewtest").write "brewed"
    system "tar", "-czf", "brewtest-1.0.0-linux-x64.tar.gz", "brewtest"
    system bin/"packslip", "create", "--project", "example.com/brewtest", "--version", "1.0.0",
           "--key", "brew.key", "--no-log", "--url-base", "https://example.com/1.0.0",
           "--bin", "brewtest", "--out", "dist", "brewtest-1.0.0-linux-x64.tar.gz"

    output = shell_output("#{bin}/packslip verify --pubkey brew.pub --allow-unlogged " \
                          "--artifact brewtest-1.0.0-linux-x64.tar.gz dist/packslip.sigstore.json")
    assert_match "ok: example.com/brewtest 1.0.0", output
  end
end
