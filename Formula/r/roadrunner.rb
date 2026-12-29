class Roadrunner < Formula
  desc "High-performance PHP application server, load-balancer and process manager"
  homepage "https://docs.roadrunner.dev/docs"
  url "https://github.com/roadrunner-server/roadrunner/archive/refs/tags/v3.6.0.tar.gz"
  sha256 "ee826978ab963ef99f7d021a86c312df36c7009bfe86480069fc270f96a8ef2b"
  license "MIT"
  version_scheme 1
  head "https://github.com/roadrunner-server/roadrunner.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d{1,3}(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "331fdacd3bc7d1cb672adc8ab2813d8525f99e2b06162e15090565f40e830112"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de13725bc57ab42678718a81ed98b600af5dadb808e0d193bba23aa114f111d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14ef38855530a174ae59e5d3686aa42aee81abc6cc5ecfc8df15cd0ce48fe036"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "770d765d116c5fe9a21da8411e79617167c7c3d17405bbbdc22b5ddaac5862d7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7362779f5199bcc9f2272f205e764897203fb17ae895862722cacd806f72b39d"
    sha256 cellar: :any,                 x86_64_linux:      "03364510ad8f93ba3a6fadd1d35825b4670bcd7616aba3bfdccb99024588e7b5"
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
