class Veilid < Formula
  desc "Peer-to-peer network for easily sharing various kinds of data"
  homepage "https://veilid.com/"
  url "https://gitlab.com/veilid/veilid/-/archive/v0.6.0/veilid-v0.6.0.tar.bz2"
  sha256 "66c5d837ab29b27041090489e504e7826e954af475ace01a203b9f7099c2145c"
  license "MPL-2.0"
  head "https://gitlab.com/veilid/veilid.git", branch: "main"

  bottle do
    manifest_sha256 "97b3ce3bed3d801c03d3708e3e8092fcb6fc17cd2c0bdda348f79d45228aa5ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c046b51659598f60254100f3c321a880057e08196fbfced037d28fba9222344c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1879d6106c744e662d3179ee54846153d4ca6fd1c2f305e1aa18b99f5cef803d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d93265876c6ab810b25ed87f9bd04af97ba7e6a01f727aa34b43912752407efa"
    sha256 cellar: :any,                 arm64_linux:       "d5947533179c0b652f129394051d92c01088662ac703ebee141337c3c85eb156"
    sha256 cellar: :any,                 x86_64_linux:      "f941d0e9417c0f483a71ee61574d47625c67eea56193f7503ed3dddbc3707fa1"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?
    ENV.append_to_rustflags "--cfg tokio_unstable"
    system "cargo", "install", *std_cargo_args(path: "veilid-cli")
    system "cargo", "install", *std_cargo_args(path: "veilid-server")
  end

  test do
    require "yaml"
    command = "#{bin}/veilid-server --set-config client_api.ipc_enabled=false --dump-config"
    server_config = YAML.load(shell_output(command))
    assert_match "server.crt", server_config["core"]["network"]["tls"]["certificate_path"]
    assert_match "Invalid server address", shell_output("#{bin}/veilid-cli --address FOO 2>&1", 1)
  end
end
