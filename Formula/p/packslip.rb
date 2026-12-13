class Packslip < Formula
  desc "Signed release manifest for vendor binaries"
  homepage "https://packslip.dev"
  url "https://github.com/jdx/packslip/archive/refs/tags/v1.12.0.tar.gz"
  sha256 "402f7ae5ee7ab2be0fb4f6aac424f768b99907d05e0e1a4a4b3f91fe0a9f2adc"
  license "MIT"
  head "https://github.com/jdx/packslip.git", branch: "main"

  bottle do
    manifest_sha256 "700395b11afd51ff9baca87a73fcdc11ff61c7a569ac9e2f542e24755dec354e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "94d11f53712f7ca9e169498ecc3d98c2efc1ca4b040289e453bc0515b9c2a2f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0db5e884d5ea63d86705d2c03351e052dd3ba18a7d58b43e0ce5fc63e645e284"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6c4889ac7d9be2e054664a15d0af12611c94aa16ed840827407b8bd9fea11c3a"
    sha256 cellar: :any,                 arm64_linux:       "141df2212612d4e47f3adb17714d81fd388bd616de820d6ae256932b76de977c"
    sha256 cellar: :any,                 x86_64_linux:      "b0a9ec196c90190f520869d47fd9a15dbef80c9a9fc30a4f29298683bbb1fea6"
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
