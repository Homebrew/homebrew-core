class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.5.tar.gz"
  sha256 "fb8d07ac148191c76710911cae6a8b54212e433f5b1f9dbb69aa383f153fbf98"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "39ff5876207eee323fb4ce7ad5f03df90e9a17f2b3769485c87a2d683238aedb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "95250f94652a768a248dc4fd33bb80e6d120a8844999fd8c3f705fa1bfdb2e56"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e2c13439eab5d08274adb32ab695f43302add0a451177aec8a9d3b6b38b638fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "699ceae23452b7c08031f37d7e260148b265540870f30c387a82d49bbb25cf08"
    sha256 cellar: :any,                 arm64_linux:       "ba5f238b48a29c8f0b1b655d92ff7e307695bd822639216f71343f6f22bc226c"
    sha256 cellar: :any,                 x86_64_linux:      "207f1e848c8193c00cca44a0fe95425e5528f163d9588fcee6114b3ad72d3920"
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
