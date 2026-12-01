class Localai < Formula
  desc "OpenAI alternative"
  homepage "https://localai.io"
  url "https://github.com/mudler/LocalAI/releases/download/v5.1.1/LocalAI-v5.1.1-source.tar.gz"
  sha256 "72068477cb598e4ea80be42bf21af1b6c5977912d01806f02551a75ccecaae53"
  license "MIT"
  head "https://github.com/mudler/LocalAI.git", branch: "master"

  bottle do
    manifest_sha256 "ebad3070e80f556698007c8064225dbc091868309ba16c3429dabc8727a64609"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "52ab5c61edc6570cbdf3e3adeb77df7e4284045363ffc0499c96b2e170c0cc40"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ccdb3840b7b746b7090749f53589cb0a351f2d526f6d3e4acf984318fe9fbef8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6f8570c7dcf6935bc5af1b8614a21abc1cfd3418ed0b375e37e66a017b1c85d8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e36ffa978e4255452367663aa7e576704658cfc0afaef2df9610e918d8d054d"
    sha256 cellar: :any,                 x86_64_linux:      "96e58a3e965274202a1e1e8c4271ba29f68666769dc204e48c4da1a466a5792b"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "protobuf" => :build
  depends_on "protoc-gen-go" => :build
  depends_on "protoc-gen-go-grpc" => :build

  def install
    ENV["SDKROOT"] = MacOS.sdk_path if OS.mac?

    system "make", "build", "VERSION=#{version}"
    bin.install "local-ai"
  end

  test do
    addr = "127.0.0.1:#{free_port}"

    # The add-on owner opens `/` at startup, which the Linux test sandbox denies
    with_test_process(bin/"local-ai", "run", "--address", addr, "--addons-enabled=false") do
      sleep 5

      response = shell_output("curl -s -i #{addr}/readyz")
      assert_match "HTTP/1.1 200 OK", response
    end
  end
end
