class OpcuaCommander < Formula
  desc "Terminal client to explore, monitor and control OPC UA servers"
  homepage "https://github.com/node-opcua/opcua-commander"
  url "https://registry.npmjs.org/opcua-commander/-/opcua-commander-1.4.2.tgz"
  sha256 "7b107777808b9d88049c27d3d607929832fad15012570cfe4087058edc9f27c8"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opcua-commander --version")

    # creates its client certificates, then tries to reach a server that is not there
    endpoint = "opc.tcp://127.0.0.1:#{free_port}"
    output = shell_output("#{bin}/opcua-commander --endpoints --endpoint #{endpoint} 2>&1", 1)
    assert_match "cannot get the endpoints of #{endpoint}", output
    assert_match "ECONNREFUSED", output
  end
end
