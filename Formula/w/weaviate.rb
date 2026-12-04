class Weaviate < Formula
  desc "Open-source vector database that stores both objects and vectors"
  homepage "https://weaviate.io/developers/weaviate/"
  url "https://github.com/weaviate/weaviate/archive/refs/tags/v1.41.1.tar.gz"
  sha256 "8988781ae7418953ff80052e324ec9e5b2845d6b74f988cd681ad33bc25d3d49"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8b44722622433574c980b01df0fd15291d93df47d058158ea3a689991b10506b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c4d34a7efcba6d769ab8f2638233fb3c3561b1fd64fa86f2f9e23685d7335430"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c4d34a7efcba6d769ab8f2638233fb3c3561b1fd64fa86f2f9e23685d7335430"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c4d34a7efcba6d769ab8f2638233fb3c3561b1fd64fa86f2f9e23685d7335430"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d6d60055b365649f5fbe92658a48292d5bcbcb55dea4cb7946ff5895b0561fc4"
    sha256 cellar: :any,                 x86_64_linux:      "96f260a2ba5de5fb0fd47eccd37903debb15a0dedaf7e1b9fc8cc4a50af4db21"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/weaviate/weaviate/usecases/build.Version=#{version}
      -X github.com/weaviate/weaviate/usecases/build.BuildUser=#{tap.user}
      -X github.com/weaviate/weaviate/usecases/build.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/weaviate-server"
  end

  test do
    port = free_port
    pid = spawn bin/"weaviate", "--host", "0.0.0.0", "--port", port.to_s, "--scheme", "http"
    sleep 10
    assert_match version.to_s, shell_output("curl localhost:#{port}/v1/meta")
  ensure
    Process.kill "TERM", pid
    Process.wait pid
  end
end
