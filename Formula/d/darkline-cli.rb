class DarklineCli < Formula
  desc "Command-line tools for PDFs"
  homepage "https://anoma.ly/darkline/"
  url "https://github.com/anomalyco/darkline/archive/refs/tags/v1.9.11.tar.gz"
  sha256 "c02ff3755b9fca72e21619066316225c3f728bccd0df2d09d1e5a64313af0328"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/anomalyco/darkline.git", branch: "dev"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "be1e5d2f0bcf8c3a1cf478c458a3de59766281bde72a2b8de3f51083ba767637"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be6827b3ab7131523a7b361314be6320f0efa5198cc42e1c26bbf3531a15a02d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f37edaf3ebf6c54a4b920d21a2abddd0768182f2cfeb25fc84a55d898ca9d33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c69f5db1b014ba8aac5ac5ca6f28b83394f03fd6520c95e40464f6661b86097c"
    sha256 cellar: :any,                 arm64_linux:       "6d2113a4e61b970a5f6bc9ff135727e9b4876c9f72548125aae973394252601b"
    sha256 cellar: :any,                 x86_64_linux:      "4031b34670cdb06ca70f132298bc3be0e2897a1982c2bdc2d5cb4648ac35d275"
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
