class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.3.1.tar.gz"
  sha256 "1931574ff51df646706d21cef68a7eebfe5d84534437663c53afcaf149f815ba"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "29c66234cf539179ae897ee459bd963cb1185a5754b6aa7a9c5cfb88d55eee4f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "15eea85912ba1337fa64be7a216b5e16061ab3895c1591f5627ce04742bd9b45"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05dd9cd7e07c99e466b13416901884733b535df9b6b62d32c561aaab4da9897e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7a0955940beed37154b723fc66906ea7c643562879accb4f1db9d72f3257382e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78967e1392abe0e973a19ed188e98dde5b07ef4c356aef6b84bb7bef9470f0bd"
    sha256 cellar: :any,                 x86_64_linux:      "1f3d6b069643e95833135e6df23c7eb4859e77d7e328cea9955da09b885eb138"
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
