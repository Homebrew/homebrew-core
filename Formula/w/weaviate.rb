class Weaviate < Formula
  desc "Open-source vector database that stores both objects and vectors"
  homepage "https://weaviate.io/developers/weaviate/"
  url "https://github.com/weaviate/weaviate/archive/refs/tags/v1.41.3.tar.gz"
  sha256 "ca6b319e916f71f29fbfc387b10c9d9dd58e6a91f7d306480ca69c22919a3c7f"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c2096010bc957460a29ddcf097c4f5fb7f96557e2216cee135c17b21a2187a2a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b71f461a5da8a3739bd4e0679c5ca4e08f772e295ca7e68578612ae3eb8857b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1b71f461a5da8a3739bd4e0679c5ca4e08f772e295ca7e68578612ae3eb8857b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1b71f461a5da8a3739bd4e0679c5ca4e08f772e295ca7e68578612ae3eb8857b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7ea0cc8948d6f5d65945aca76c514553d4364635f4a77d6554d67d14fcebd4db"
    sha256 cellar: :any,                 x86_64_linux:      "2a881e0fdc4a1d366f916e0288a6685e8a5b2f7adcfafe5dd47127f7ff1323a1"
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
