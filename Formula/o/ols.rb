class Ols < Formula
  desc "Language server for The Odin Programming Language"
  homepage "https://github.com/DanielGavin/ols"
  url "https://github.com/DanielGavin/ols/archive/refs/tags/dev-2026-12.tar.gz"
  sha256 "c7f41c95bdd9ffe6b03391a785d49280352ef726285c94bc460ca68d58840850"
  license "MIT"

  bottle do
    manifest_sha256 "4fb64f9dece89b9e32150cd0397a4b81a3aacfd92e94e67cf1f626bab38a7bd6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c23c2fc9293ebb4225a8353dedd2f8de174303679cb9df0a91d8fe9b2f768c34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ede46ca60e6735eff0800fc4651f3d4bb35c32f0e0121f998a369c8fcd669e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86c956833cf4c71a0a63d288b08ff565b9979fb10deecdbbc51f3abdfa131d43"
    sha256 cellar: :any,                 arm64_linux:       "09bff2e46c3b86947e3c24e898e0890ddb05fefbc0e5fa849ec1cca82aa38796"
    sha256 cellar: :any,                 x86_64_linux:      "e0cc5f9b1a7501ed8dbcbe0c9d7ddbdb3ff439f239898718cad7b2aa97a57b52"
  end

  depends_on "odin" => :build

  deny_network_access!

  def install
    args = %W[
      -out:ols
      -collection:src=src
      -define:VERSION=dev-#{version}
      -o:speed
      -no-bounds-check
    ]
    # Odin defaults to x86-64-v2, which is newer than Homebrew's oldest supported x86_64 CPU
    args << "-microarch:#{ENV.effective_arch}" if Hardware::CPU.intel?
    system "odin", "build", "src/", *args

    libexec.install "ols"
    pkgshare.install "builtin"
    (bin/"ols").write_env_script libexec/"ols", OLS_BUILTIN_FOLDER: pkgshare/"builtin"
  end

  test do
    json = <<~JSON
      {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "initialize",
        "params": {
          "rootUri": null,
          "capabilities": {}
        }
      }
    JSON

    input = "Content-Length: #{json.size}\r\n\r\n#{json}"

    output = IO.popen(bin/"ols", "w+") do |pipe|
      pipe.write(input)
      pipe.close_write
      sleep 1
      result = pipe.read_nonblock(65536)
      Process.kill("TERM", pipe.pid)
      result
    end

    assert_match(/^Content-Length: \d+/i, output)
    json_dump = output.lines.last.strip
    assert_equal 1, JSON.parse(json_dump)["id"]
  end
end
