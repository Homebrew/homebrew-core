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
    manifest_sha256 "8818b3166ff11a0908ae68a32f34804c8d8620e879018a669620e84a879741c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7716007a4332f6c906d96e19c327d6d845590127772b7aaa82d085549f4f52c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7716007a4332f6c906d96e19c327d6d845590127772b7aaa82d085549f4f52c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7716007a4332f6c906d96e19c327d6d845590127772b7aaa82d085549f4f52c5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7c44ef269e7a959d8f93b81de9067fcabf0ea3a7296aa842f29d3d5e47d40351"
    sha256 cellar: :any,                 x86_64_linux:      "0c7f056e36e2c322f143cc015d2a2f117f809a1736cd5d835605f21e14c13b5a"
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
