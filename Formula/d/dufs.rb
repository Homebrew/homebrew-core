class Dufs < Formula
  desc "Static file server"
  homepage "https://github.com/sigoden/dufs"
  url "https://github.com/sigoden/dufs/archive/refs/tags/v0.49.0.tar.gz"
  sha256 "9efc7aeb1ac218141b2a2c08bd13e474c56bc3cef3eddc53644a93b56b6bc6ed"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "a720b0f6218d756119c62e73e7d0ab0d0eb740894579229734df99dabdcbcac9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26750e13ed0413f6cc0f486d6394b7cfdb3a8463f4b62fe59ee8d490d42ee21a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eaef9fd12b1508b229eef61bd8f220b46022a572f6ed36f1dfabc36312c294e7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2d1fc14dbba9fc543316a8383faf2af2dc88492151c482c740317fb7eb5f08e"
    sha256 cellar: :any,                 arm64_linux:       "ce53c6abd809984d67b902745638fd493af50cf7b08430613a0edf22c51cbebd"
    sha256 cellar: :any,                 x86_64_linux:      "09d49b4fd080f728ea5bad16a28c9fa79fdf830f645a828ab37fd456072a74f6"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"dufs", shell_parameter_format: "--completions=")
  end

  test do
    port = free_port
    with_test_process(bin/"dufs", bin.to_s, "-b", "127.0.0.1", "--port", port.to_s, signal: "INT") do
      sleep 2
      read = (bin/"dufs").read
      assert_equal read, shell_output("curl localhost:#{port}/dufs")
    end
  end
end
