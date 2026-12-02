class Packslip < Formula
  desc "Signed release manifest for vendor binaries"
  homepage "https://packslip.dev"
  url "https://github.com/jdx/packslip/archive/refs/tags/v1.11.6.tar.gz"
  sha256 "f5a2b688f35b9e94266598f2f6fb993f3fdda1de148ec515c71b87a74d41d49b"
  license "MIT"
  head "https://github.com/jdx/packslip.git", branch: "main"

  bottle do
    manifest_sha256 "8a99273e7842cbb88d6cf988c005819cb4d50bd5a18523a5f2a4b3af1105eadc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "179c1c57dc2432bc590da75a6a7db8ae3e8bb77fa46dbfd80e90286074ff14cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d89bc625daec0d68c7be45cd089211c57dd850c9b51f392d053617a3a9ad44ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e833966b2a180597f06a2c69672885cb47d2d79802b9e02f29673e7a53979a85"
    sha256 cellar: :any,                 arm64_linux:       "1aa7adfe6a9ab611331b439eb22772f6aaa1dc05cd6e2475d64228bffc23daee"
    sha256 cellar: :any,                 x86_64_linux:      "d1dc9ae388ef0029e3d17d90a3d2c7b0fb7581a1112e9d0a8c560469f13d53dd"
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
