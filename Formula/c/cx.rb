class Cx < Formula
  desc "CLI for querying and managing Coralogix observability data"
  homepage "https://github.com/coralogix/cx-cli"
  url "https://github.com/coralogix/cx-cli/archive/refs/tags/v0.1.43.tar.gz"
  sha256 "45aa0baa4eb0e261c448a251c7f679494bef943a89e6a57b08be16b53326e1d5"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3385fe3856eddb669719188140f50708d8d4d30d7ec977a4c2d5aea0fc9f9ebb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "db8009efee78e9e513c07f35f5d65ea3642105e62e6f42c1002b10548da0c96a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0cbc1c639ae7d6681fe493066ae771fb7192ac344349c9229f59f6ea9269bd7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29eb003d04f371f75b2fc70a6ed7eca629b6599dbf0bda483c4789cb3f5dc81b"
    sha256 cellar: :any,                 arm64_linux:       "82d72d4cc97340f5af0d3516fecf0c5b7d7d8f2562b6729b6c4a9cb1dc75f58a"
    sha256 cellar: :any,                 x86_64_linux:      "c12ada89317f9df5fe1b504f1375f08fdd49ce56537572c70622df766256672c"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["CX_NO_UPDATE_NOTIFIER"] = "1"
    assert_match version.to_s, shell_output("#{bin}/cx --version")

    schema = JSON.parse(shell_output("#{bin}/cx schema"))
    assert_equal "cx", schema["name"]
  end
end
