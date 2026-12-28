class Lighthouse < Formula
  desc "Rust Ethereum 2.0 Client"
  homepage "https://lighthouse.sigmaprime.io/"
  url "https://github.com/sigp/lighthouse/archive/refs/tags/v9.0.0.tar.gz"
  sha256 "44545007ea7f0c550abae5010fc55594184a0860b91849777c7ecdbd7196151a"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4465698f14a10e22dd5c7745929dbff2d8b354b17ff70c1563d11438025c96f5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd82fc2d785a4c967289af17bdf4f4119a83984ceaf216393f1c0dff5eda7353"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "139662a74d3b2c4923485a8d73503c0eca1cd24cee9b62383b4d1f003c4ff950"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b309ef203ee119428f840bbc43145f2f2324ae4f2b9ff9436f072e21da17eb8e"
    sha256 cellar: :any,                 arm64_linux:       "2dbba9cff5103d22db82ec38bab1cddb24e9c4a9629b4baa1345423f61800f26"
    sha256 cellar: :any,                 x86_64_linux:      "be929eec7aa5db34d28b8ec5db480ef347585cee6973222592a125e016cc2d31"
  end

  depends_on "cmake" => :build
  depends_on "protobuf" => :build
  depends_on "rust" => :build

  uses_from_macos "llvm" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["PROTOC_NO_VENDOR"] = "1"
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "lighthouse")
  end

  test do
    assert_match "Lighthouse", shell_output("#{bin}/lighthouse --version")

    (testpath/"jwt.hex").write <<~EOS
      d6a1572e2859ba87a707212f0cc9170f744849b08d7456fe86492cbf93807092
    EOS

    http_port = free_port
    args = [
      "--execution-endpoint", "http://localhost:8551",
      "--execution-jwt", "jwt.hex",
      "--allow-insecure-genesis-sync", "--ignore-ws-check", "--http",
      "--http-port=#{http_port}", "--port=#{free_port}"
    ]
    with_test_process(bin/"lighthouse", "beacon_node", *args) do
      sleep 18

      output = shell_output("curl -sS -XGET http://127.0.0.1:#{http_port}/eth/v1/node/syncing")
      assert_match "is_syncing", output
    end
  end
end
