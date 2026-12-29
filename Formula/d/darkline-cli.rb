class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.3.tar.gz"
  sha256 "a53be4912ed9db4e737da2dd12f928aad1d099c266aee9a66ded5f9cf3c823bd"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0a07ae6549312d8810025ccd558cb3836a71206a35b2c897b34fcdeafa3c87dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cdaa79d74b216958f2fc0b2b0490e0257e7ade39396cb5702185752fcb7b1e16"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3941c2d4e8eeaee9fdf6f46198ca024c1bef3f4693d80b5cd126a269caca536e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2da39352841e526ef12e51873b94ce5c80f9b313317c9ae85807035d34a732f6"
    sha256 cellar: :any,                 arm64_linux:       "78d97d826f199e395e41297e4393e7f5c65ee108d87a02831c0495e1bde64cc8"
    sha256 cellar: :any,                 x86_64_linux:      "389e2d00cb2eb90b419248c6d4b51105b3494691d4f1da871cdaff3acd7e1c61"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", "apps/cli/Cargo.toml"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "apps/cli")
  end

  def caveats
    on_macos do
      <<~EOS
        Only the `darkline` CLI is installed. For Darkline.app:
          brew install --cask darkline
      EOS
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkline --version")

    system bin/"darkline", "create", "-o", testpath/"sample.pdf"
    assert_path_exists testpath/"sample.pdf"
    info = JSON.parse(shell_output("#{bin}/darkline info --json #{testpath}/sample.pdf"))
    assert_equal 1, info["page_count"]
  end
end
