class Kubie < Formula
  desc "Much more powerful alternative to kubectx and kubens"
  # Original homepage `https://blog.sbstp.ca/introducing-kubie` is down.
  homepage "https://sbstp.ca"
  url "https://github.com/kubie-org/kubie/archive/refs/tags/v0.28.1.tar.gz"
  sha256 "f278c64826cd26fe2731e77afc15799c85c79347d32d62a472d49637c32ed792"
  license "Zlib"
  head "https://github.com/kubie-org/kubie.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6bb85c5d44682075285087a9c7f8c29502277a9f5cefb844093b98291830b4b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7220d51fdd72c7459d981e8fe3249acdb02a2ccac329f94a53e757e4599df2ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "13dc174ea662393453963713fed28d32bb896de9219427c77b42993cd118fa4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f034ae22e3e5804328d6c09bee1c5a6142f90a26b38cceb58bd0911d2776fa61"
    sha256 cellar: :any,                 arm64_linux:       "b24849943a84f50fa7cd490b425831421a1a1b283490b16f241e088390a50786"
    sha256 cellar: :any,                 x86_64_linux:      "148f01d6b0a1360e483939dc5e34fc41efff7d6fcc747dbcf24e37661322b9bb"
  end

  depends_on "rust" => :build
  depends_on "kubernetes-cli" => :test

  # The test connects to a local Kubernetes endpoint.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"kubie", "generate-completion")
  end

  test do
    (testpath/".kube/kubie-test.yaml").write <<~YAML
      apiVersion: v1
      clusters:
      - cluster:
          server: http://0.0.0.0/
        name: kubie-test-cluster
      contexts:
      - context:
          cluster: kubie-test-cluster
          user: kubie-test-user
          namespace: kubie-test-namespace
        name: kubie-test
      current-context: baz
      kind: Config
      preferences: {}
      users:
      - user:
        name: kubie-test-user
    YAML

    assert_match "The connection to the server 0.0.0.0 was refused - did you specify the right host or port?",
      shell_output("#{bin}/kubie exec kubie-test kubie-test-namespace kubectl get pod 2>&1")
  end
end
