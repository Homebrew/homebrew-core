class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.1.tar.gz"
  sha256 "ac2aa5fa193f759ac4f4b85fd52c9050432ff7e50a9067ead4ca7a45e7e4e649"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "875ffe929b4d00c45c9961f60ebbf477bbdc25738f2451ce147117cf05c9bcc5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "aca55922f69e511d121deb0f22df3095d72ebb82611334846da6414d36b608b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "080086806604a6df804387451b8f25a262e087ba34c890373d6ea3da63649711"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "758792b30f4ff38fcfa57a5437fa8a564693e1f4e18db59323663f16cfc193bf"
    sha256 cellar: :any,                 arm64_linux:       "6d0665d407033e378302c87792c8fcb8749e1dea0b482cf2533eeba67ff94083"
    sha256 cellar: :any,                 x86_64_linux:      "af6735d2235585f4b7913d7f36ec3e946a4c58557bf68ea6830359b7d77ae11d"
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
