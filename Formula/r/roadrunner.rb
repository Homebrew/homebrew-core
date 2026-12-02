class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "bf322edfb41e8e8fe410d9d33513972eb469097f45cc9cb18cf2dda52b1824db"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "203eba448e0cdda0e436bb738b693808e041154c4c8b6c9a5d3e50c39e110f14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d026175e9f6817dc7f289049f5ec31758bbe32b421088c9bc4dc557fd406c6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "97bb6bee43c6f1bd2a69294bb273bf05ce4ee5295f93c232152132f96257fa1e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2092bcd50c429824a16ce8391176e75378c03f492f64866672ad41afa5d9c706"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "21bc40451dbd6d90cbb63268a7eb9eea3287cf663f50801cbdd4fb3ae34213bd"
    sha256 cellar: :any,                 x86_64_linux:      "23a05016307a562605ddd6c80c54c5c5d37fcf24f9608cee173876ebd16878e4"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/roadrunner-server/roadrunner/v#{version.major}/internal/meta.version=#{version}
      -X github.com/roadrunner-server/roadrunner/v#{version.major}/internal/meta.buildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"rr"), "./cmd/rr"

    generate_completions_from_executable(bin/"rr", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    (testpath/".rr.yaml").write <<~YAML
      # RR configuration version
      version: '3'
      rpc:
        listen: tcp://127.0.0.1:#{port}
    YAML

    output = shell_output("#{bin}/rr jobs list 2>&1", 1)
    assert_match "connect: connection refused", output

    assert_match version.to_s, shell_output("#{bin}/rr --version")
  end
end
