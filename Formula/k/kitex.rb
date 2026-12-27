class Kitex < Formula
  desc "Golang RPC framework for microservices"
  homepage "https://www.cloudwego.io/docs/kitex/"
  url "https://github.com/cloudwego/kitex/archive/refs/tags/v0.17.0.tar.gz"
  sha256 "b4835da0801148a7cf998b46b24c3ac02d604e3b4c691784428ef1cb071ae783"
  license "Apache-2.0"
  head "https://github.com/cloudwego/kitex.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5fc1bfce6459eecf275a2ccbb576b12e301e27ab3ede839d0e92cc42fe4579ef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c5be1ae8ad1680dfe6b2b78e6858463388b123e12915e4f5add4eb056c736d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c5be1ae8ad1680dfe6b2b78e6858463388b123e12915e4f5add4eb056c736d2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c5be1ae8ad1680dfe6b2b78e6858463388b123e12915e4f5add4eb056c736d2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4f50e275375f52afeb738a5e5a420351b62ab3a72aa5576e667dc22e5568119d"
    sha256 cellar: :any,                 x86_64_linux:      "0bc236ae3fca87bae67c25a3724b045bb493f4b07882c1019ee9f00f71edbae4"
  end

  depends_on "go" => [:build, :test]
  depends_on "thriftgo" => :test

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./tool/cmd/kitex"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/kitex --version 2>&1")

    thriftfile = testpath/"test.thrift"
    thriftfile.write <<~EOS
      namespace go api
      struct Request {
              1: string message
      }
      struct Response {
              1: string message
      }
      service Hello {
          Response echo(1: Request req)
      }
    EOS
    system bin/"kitex", "-module", "test", "test.thrift"
    assert_path_exists testpath/"go.mod"
    refute_predicate (testpath/"go.mod").size, :zero?
    assert_path_exists testpath/"kitex_gen/api/test.go"
    refute_predicate (testpath/"kitex_gen/api/test.go").size, :zero?
  end
end
