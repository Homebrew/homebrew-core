class Packslip < Formula
  desc "Signed release manifest for vendor binaries"
  homepage "https://packslip.dev"
  url "https://github.com/jdx/packslip/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "fb1707c39186adf1cd7a929f2d05e26f5d94d1a0eb9db357d38ba684c03fc79e"
  license "MIT"
  head "https://github.com/jdx/packslip.git", branch: "main"

  bottle do
    manifest_sha256 "3674bd2b881cb0f3eea47a185e96bef0823efdd2456ec83df00a5b7ce7dfcefa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c9d2943bc1680423ce8e2e2990cd98b4e6b82d9ce8b6d2c9c6ee6f42fc0fbb41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d7512e7c4b4f385829a6a47748968530129dc6cff3f562a2f3262922fe2f94a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "78bb7518a154cefe8be7f75eeb8c38b0fd0f7c096061f747b19fa63f3bc8fb7f"
    sha256 cellar: :any,                 arm64_linux:       "08d8143388fb7b64d7e484ab1eec6e74f47f8c3127d45ecea0a01682defa8503"
    sha256 cellar: :any,                 x86_64_linux:      "279ff84b97b46a8e7bccc37070e4b46dfa4f932f48f43bec0076583ecafea6f6"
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
