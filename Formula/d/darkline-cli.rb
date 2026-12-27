class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.5.12.tar.gz"
  sha256 "798dc322b1bf55f69421c65c3049708abfb54447e3a399e399b85e4b2852a5d3"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ea5c4d5bac9f852b8ca17d43e401edcad1e171d79690667f090afd36c3917a62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1203b5d92de9fed9e9d4065b2e54970cc640ff24634b996c2b4fbf39f3f7fa5b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "149753a2cc6d73bfcd115214c95776916d1d8c2befe25a412665803e6d94ab02"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0efad85068c600567cf342ceb7225f939025f6e2d5c6065960e9628032c6db15"
    sha256 cellar: :any,                 arm64_linux:       "4b0cf0575d11904b180ddf09356d6d51f51ee76f151bab2e43e2574fc54f80ad"
    sha256 cellar: :any,                 x86_64_linux:      "4a886b06bfe7449528b1d71e7b5648602357cfe25f678d880e9b02ce986ed857"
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
