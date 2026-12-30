class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.10.tar.gz"
  sha256 "bed7a347f6e4846ae4fb2e1a563da0e9cc883df2bbcf55a06a30b1e499e034d2"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ebba1132abcdedf18f94d2d91f4e6e9086e15cf32c72310a259c3463ec492fa4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bcf77be0f9bc082a5159fa98b95131d67ec15bfc5ab26b4b5feaa31c14bc2348"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0875d49da3d86a01f8b896734a49692e016bafa85e9c198b196c06220060eab3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7fdac9d7d1d96ddc2315b35493d7384ce7c66b9d0260e25649b677e7f4324135"
    sha256 cellar: :any,                 arm64_linux:       "e221f0d0fcc5ea0b211aa49c8be29db3c5d272c2bf89373dd530f46e2f050322"
    sha256 cellar: :any,                 x86_64_linux:      "aedc18248056c46dc91c1a3e4eb8c0b9bf146cd5c66782530e29720a3c82c7ac"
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
