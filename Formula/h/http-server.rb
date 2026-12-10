class HttpServer < Formula
  desc "Simple zero-configuration command-line HTTP server"
  homepage "https://github.com/http-party/http-server"
  url "https://registry.npmjs.org/http-server/-/http-server-14.1.1.tgz"
  sha256 "9e1ceb265d09a4d86dcf509cb4ba6dcd2e03254b1d13030198766fe3897fd7a5"
  license "MIT"
  head "https://github.com/http-party/http-server.git", branch: "master"

  bottle do
    rebuild 2
    manifest_sha256 "d9c6b475faf39de79c0dd91f970f64f4cbf9f9432a4e8bbf90e02647a4674f12"
    sha256 cellar: :any_skip_relocation, all: "255fa4f7d541f2485fc11af34b8d240785fd6b364d7e98eae44800da7dcf87d1"
  end

  depends_on "node"

  conflicts_with "http-server-rs", because: "both install a `http-server` binary"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    port = free_port

    with_test_process(bin/"http-server", "-p#{port}", signal: "HUP") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused --head http://localhost:#{port}")
      assert_match "200 OK", output
    end
  end
end
