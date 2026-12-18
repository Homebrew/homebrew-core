class NodeRed < Formula
  desc "Low-code programming for event-driven applications"
  homepage "https://nodered.org/"
  url "https://registry.npmjs.org/node-red/-/node-red-5.0.11.tgz"
  sha256 "0aa16fcf671b36c6728bf921930cf9d4086eef08ed3dacb171f84e8ed2cd3512"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "1f7511dde93b7289a17a86f39a90dbe249ae058c439cf4903555ce8a1299f302"
    sha256 cellar: :any,                 arm64_golden_gate: "32d24db31254176d22bc51197be77648414fd1ee50e448a8f149995b7f29e779"
    sha256 cellar: :any,                 arm64_tahoe:       "5f84bd47748f4521910c304a11ec5568eed315bf53092b312f514dc4fbd4f10a"
    sha256 cellar: :any,                 arm64_sequoia:     "5f84bd47748f4521910c304a11ec5568eed315bf53092b312f514dc4fbd4f10a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4be22291d448810981349e8403d4bc6abcb1183778b97468a6a9062bcdadbf81"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "79dc165bcaee8a4ce6069a04ef2aa1754def45ac0633649ec8b931c1852f3080"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  service do
    run [opt_bin/"node-red", "--userDir", var/"node-red"]
    keep_alive true
    require_root true
    working_dir var/"node-red"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/node-red --version")

    port = free_port
    with_test_process(bin/"node-red", "--userDir", testpath, "--port", port.to_s) do
      sleep 5
      output = shell_output("curl -s http://localhost:#{port}").strip
      assert_match "<title>Node-RED</title>", output
    end
  end
end
