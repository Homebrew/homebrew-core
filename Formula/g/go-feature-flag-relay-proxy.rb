class GoFeatureFlagRelayProxy < Formula
  desc "Stand alone server to run GO Feature Flag"
  homepage "https://gofeatureflag.org"
  url "https://github.com/thomaspoignant/go-feature-flag/archive/refs/tags/v1.60.0.tar.gz"
  sha256 "ec1dd3663d958f46a6b8253b8e4fe0eebcaf311aecf2a9d96a1b1d24adb6540b"
  license "MIT"
  head "https://github.com/thomaspoignant/go-feature-flag.git", branch: "main"

  bottle do
    manifest_sha256 "e5e99436b1035b743b11572c71d0e1ade54a07bfcf31ba1d1fad17c64634efdd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c2872fd9f3b4f3de16ee526233efe395a18de8b64cc10c096102f0c583d8964"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c8f4dc082d045beb79eb6933e6022cf3a713e6c298c6e956dfffa636400b629d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86f06685df2e878f084de1f92179683b537bca9c26016fc1e6da16a5fdd45072"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "42b9bd1ebccbd909c972afcfd2c372f80c5d76e68be8eaeddf2f33d80a31e435"
    sha256 cellar: :any,                 x86_64_linux:      "17af539a4adb46ed1ba3cef1fa91112e50c083b914b919928ca1be3a2844b877"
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
