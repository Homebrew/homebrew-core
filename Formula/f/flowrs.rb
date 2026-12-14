class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.1.tar.gz"
  sha256 "ac70127daea8151d8f8b74cfc6ebb8093bd689ae9d0629a0b239324b34bfd532"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "dbbfa8b06edb2f7c7c4fdc262b179f2729ec948a726e9ce68658d837a4705d14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b9d1f1a36635ea0b775d079af05f93e04fc8d9dfb9fad962ea4c836e52549090"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "853bd15d09612c00a88ff51ddb2b11ae24b7e73dd1b51d09fdfe5beb7ab04f30"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df1d1f44fc9e666c78fcfc19665464cf84eed8fb511436dfde80e2b13a40f371"
    sha256 cellar: :any,                 arm64_linux:       "d4734d727eb403a2c065199b302a91c5ead0d7dafe13c311efe45424fad420fc"
    sha256 cellar: :any,                 x86_64_linux:      "26d4f1ddada83983e45e984d898e294aae920a8b7e09c515f5a98cf39dc40964"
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
