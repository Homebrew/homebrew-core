class Packslip < Formula
  desc "Signed release manifest for vendor binaries"
  homepage "https://packslip.dev"
  url "https://github.com/jdx/packslip/archive/refs/tags/v1.12.2.tar.gz"
  sha256 "8e9503673605edb20ef9452b8a99192f3cb5bf6eba79527a28e29e52aea6bd25"
  license "MIT"
  head "https://github.com/jdx/packslip.git", branch: "main"

  bottle do
    manifest_sha256 "d5d8cf8a9e556017a6948f8ff10db0ae6108b84a0422c2e0eb51e6e82474e995"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "247831ad9105946f9a889cd6c08e721efcff74d83ac21f55af510a4c024f6e28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0cbcacdc38b9e1dcd3989a1ca5c9f23628c97ce5d016c125ef4e5e68213aa35"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4eb5bb3dee54f3aec8bc5ecc28b335dc67fcf2768b0b68b76d46efc32490a16a"
    sha256 cellar: :any,                 arm64_linux:       "1e9ad454990bc2ebe6c20329c55419076fabfa14dab46556b5240f5c59d00119"
    sha256 cellar: :any,                 x86_64_linux:      "8dd1bd30c4e46f7274feb57eb468b8ed844d4da6b7958126b9ef35a9f91b8cad"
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
