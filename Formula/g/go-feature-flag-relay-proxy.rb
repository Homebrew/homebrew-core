class GoFeatureFlagRelayProxy < Formula
  desc "Stand alone server to run GO Feature Flag"
  homepage "https://gofeatureflag.org"
  url "https://github.com/thomaspoignant/go-feature-flag/archive/refs/tags/v1.61.0.tar.gz"
  sha256 "d7602c616bcef5182bd35d6e8786a473216451b2d29a49a17f93cc7294bd2084"
  license "MIT"
  head "https://github.com/thomaspoignant/go-feature-flag.git", branch: "main"

  bottle do
    manifest_sha256 "6fe2ac9f7bc5b7f6425c646287b43de5726737be0ed49c85960ff3881d273b28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d72e9f76d5adfee897547b5cae4114797fd8455c6467338e112c7b0b0b910ed5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e05453b3e11a265229a6ca4ec3d0ef90a58d13032625eac042e4311425af2ef8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dc6ab24f78bf444b17b758f96f713d00ac0d2ca7ce5f4eb3ee93c1aabc160182"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d2d160fb8929cd9bb51923618ba78666a445339ca99afe066cc2d2610f4ce499"
    sha256 cellar: :any,                 x86_64_linux:      "62ddb5f501f60eb5afbddee801b73979c7727757e8c775f7f6bf8fb4d5f29191"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/relayproxy"
  end

  test do
    port = free_port

    (testpath/"flags.yml").write <<~YAML
      test-flag:
        variations:
          true-var: true
          false-var: false
        defaultRule:
          variation: true-var
    YAML

    (testpath/"test.yml").write <<~YAML
      listen: #{port}
      pollingInterval: 1000
      retriever:
        kind: file
        path: #{testpath}/flags.yml
    YAML

    with_test_process(bin/"go-feature-flag-relay-proxy", "--config", testpath/"test.yml") do
      assert_match "true", shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{port}/health")
    end
  end
end
