class Weaviate < Formula
  desc "Open-source vector database that stores both objects and vectors"
  homepage "https://weaviate.io/developers/weaviate/"
  url "https://github.com/weaviate/weaviate/archive/refs/tags/v1.41.2.tar.gz"
  sha256 "6ce83c898ca318e6ed069331f7cad7374bfe49aa9ca819941f16ed817ce88b44"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a551c562e357b77971a3f62000472c339cf40394503d804cf2dd36301af1b5be"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06a6ca019227bfa6b16dfcb67dc6e8a75b7850347dec5583cc61e2c40d3ede88"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "06a6ca019227bfa6b16dfcb67dc6e8a75b7850347dec5583cc61e2c40d3ede88"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "06a6ca019227bfa6b16dfcb67dc6e8a75b7850347dec5583cc61e2c40d3ede88"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9b0cb84220d8e2a11e6a311dba19b792dccb6646fbd2a85ae3109f5d97a99d62"
    sha256 cellar: :any,                 x86_64_linux:      "dc66a36670fd65dd692ad8419646262ee63af69ab62b5af62b526f0a5842ccd6"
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
