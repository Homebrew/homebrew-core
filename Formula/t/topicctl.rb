class Topicctl < Formula
  desc "Declarative Kafka topic management"
  homepage "https://github.com/segmentio/topicctl"
  url "https://github.com/segmentio/topicctl/archive/refs/tags/v2.0.2.tar.gz"
  sha256 "fb97094222529c018917a0ac29cfd139b6991a168634eb067f7eb4b26b8424b5"
  license "MIT"
  head "https://github.com/segmentio/topicctl.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "338a5aafafa372dd722dc2b0df1be04e25d528d25c504cbac0817526848988e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5cf0e02b11ed617ae011168ae188bd69dbff2b52de59c11eb1c855aba3984a28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5cf0e02b11ed617ae011168ae188bd69dbff2b52de59c11eb1c855aba3984a28"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5cf0e02b11ed617ae011168ae188bd69dbff2b52de59c11eb1c855aba3984a28"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e53781d90eaffd6583bb67d3764dfcd49b34bc22d1b47198b5417c4aa1b3b63f"
    sha256 cellar: :any,                 x86_64_linux:      "4847bd389687789b404708520b19def5b5f43aeedb797d3c8c8dc51863094d6b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/topicctl"
    generate_completions_from_executable(bin/"topicctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/topicctl --version")

    (testpath/"cluster.yaml").write <<~YAML
      meta:
        name: test-cluster
        environment: test-env
        region: test-region

      spec:
        bootstrapAddrs:
          - bootstrap-addr:9092
        zkAddrs:
          - zk-addr:2181
        zkPrefix: /test-cluster-id
        zkLockPath: /topicctl/locks
    YAML

    (testpath/"topics").mkpath
    (testpath/"topics/topic-test.yaml").write <<~YAML
      meta:
        name: topic-test
        cluster: test-cluster
        environment: test-env
        region: test-region

      spec:
        partitions: 9
        replicationFactor: 2
        retentionMinutes: 100
        placement:
          strategy: in-rack
        settings:
          cleanup.policy: compact
    YAML

    system bin/"topicctl", "check", "--validate-only", testpath/"topics/topic-test.yaml"
  end
end
