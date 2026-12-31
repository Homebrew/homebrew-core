class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.16.tar.gz"
  sha256 "e963961ef14267f670744c960b7fc450e67da1ec81d947b229de5d97e997e828"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "c7f81bc27105ee40dc164a91e73d3895a674bf2f2ddf8d8868850b6f4ffc384c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "996f9ba8966856556224751d880975ad5938ec15d19b2e074c59745c8df5b785"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6dc0cda252c514646296834e83ffd720cc902e7f45bb849891044f4543ebce76"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1705a85aec4361fadc0b14008383a686e55c4fcfb43b0aecce4a23ca9544673"
    sha256 cellar: :any,                 arm64_linux:       "cbd559b907d96ad46e168e21e89644797909217de758a4e59d4b9f944e4ab95a"
    sha256 cellar: :any,                 x86_64_linux:      "3c8ca48cf5f4e9e242d402c509f753c67b421a5eaee0b309b628f9e8cbecce29"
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
