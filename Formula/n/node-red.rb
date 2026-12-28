class NodeRed < Formula
  desc "Low-code programming for event-driven applications"
  homepage "https://nodered.org/"
  url "https://registry.npmjs.org/node-red/-/node-red-5.0.12.tgz"
  sha256 "4a2927f1451be0c06152bef91315edff959a0aaedaecf66be409b10b0a560323"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "6e57ce243ade49c0187e434773fa634749f877e811ab9d3c40fa6a3569ca0034"
    sha256 cellar: :any,                 arm64_golden_gate: "90ff26eb790ff0701083e89fc280e8ccb13100e2859f8e5a837c60cdae5e3d5f"
    sha256 cellar: :any,                 arm64_tahoe:       "90ff26eb790ff0701083e89fc280e8ccb13100e2859f8e5a837c60cdae5e3d5f"
    sha256 cellar: :any,                 arm64_sequoia:     "90ff26eb790ff0701083e89fc280e8ccb13100e2859f8e5a837c60cdae5e3d5f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e822a0cc8c8de47a683a866c93c6edfcaf8e25b3f73ba4081ee46b4d636f4e02"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5a332898af2d1682983399d9039c4e3a1e3378c96b48ef54723cf07a1d89ac99"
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
