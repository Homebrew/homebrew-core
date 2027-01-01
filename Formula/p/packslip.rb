class Packslip < Formula
  desc "Signed release manifest for vendor binaries"
  homepage "https://packslip.dev"
  url "https://github.com/jdx/packslip/archive/refs/tags/v1.13.1.tar.gz"
  sha256 "de36715cf9896182fc6dd2baaef4e56c2226ada1dc0cc6762a461acc298e52da"
  license "MIT"
  head "https://github.com/jdx/packslip.git", branch: "main"

  bottle do
    manifest_sha256 "801b34bce7bd7f96165fc54e02f097b440924486782e64f76e59bf2bcbc33b05"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00b28d6fc724cb09f8db420847fca812532526ebbd716f4241e3574c13301ca7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b3cd542312d6953de97e04780e4c32100d936a9606599a08fc56389e857db7bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c68b8146bde8b7682e88f60ad25da30d3f7c7f2c7e29e9b85a7d381f91745876"
    sha256 cellar: :any,                 arm64_linux:       "a0f8f5598413c65003361447a55f50afed18d2963bc40b433f95d2f6b5ba7511"
    sha256 cellar: :any,                 x86_64_linux:      "db56b9b55417ba6fbd17dff7ad232d23e8875529b75c4a84ee3bd9be4a99d947"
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
