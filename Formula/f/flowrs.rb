class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.0.tar.gz"
  sha256 "38f87cc9ef7b9b4d5d0dd1b435b7267f8063c3366dcd6e5b3cac4fadc3849edc"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "aeb58673efb120aa02e4e5422266adc95e0fc9373eec337387db5efa7956be0c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9098214d7ee46655ec9945de5bf498c1c1d2cfaa27e1833eb2ab28c68bcd4f6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b027b7a74af3363a10911eecfc4ae449312e25141f62233f4dc5f47dff7f67eb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "31f92d575e3c2c97201b774eb6c8d9a09a8e92ba613c3b2695ade356ece83379"
    sha256 cellar: :any,                 arm64_linux:       "1276955767773cdd7f071353cb18189bc6679062b18cf75499ab5d4de60d5ce8"
    sha256 cellar: :any,                 x86_64_linux:      "688a866193cee5a53653dca49715dc9dfc4f7baf7ca0672885bc8036d5d0f3bc"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
