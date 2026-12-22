class Kagent < Formula
  desc "Kubernetes native framework for building AI agents"
  homepage "https://kagent.dev"
  url "https://github.com/kagent-dev/kagent/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "0985e7cc498190763657e2247a44facf6287bc83cb13c4c4e23a460f8100bfcf"
  license "Apache-2.0"
  head "https://github.com/kagent-dev/kagent.git", branch: "main"

  bottle do
    manifest_sha256 "3a3c3a87edbf8532717a2cbf916c2e314eedb984cca620d9a17936cdc52cfe6c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "46a3eb7a3558a75c57914f36e64c7b654abef533dc6ccc2a01c3f1c82ef9093c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a72e579d80cd7ba284e5df9542f6c74a499aeac38104933d4cdde49699da4ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9e09198ea5080cdf9be3c1d0c27f532c7c025044c8063d745ade8fb3b0a86ab9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "acc7e7a453836b472b559819efd87583b068481f66689d103fe2fb01e2245a10"
    sha256 cellar: :any,                 x86_64_linux:      "3bd5be0002dc097d3adb69a18d353270753096d9cded4049572883e78dbc1ff7"
  end

  depends_on "go" => :build
  depends_on "kubernetes-cli" => :test

  allow_network_access! :test

  def fetch
    system "go", "mod", "download", "-C", "go"
  end

  def install
    cd "go" do
      ldflags = %W[
        -X github.com/kagent-dev/kagent/go/core/internal/version.Version=#{version}
        -X github.com/kagent-dev/kagent/go/core/internal/version.GitCommit=#{tap.user}
        -X github.com/kagent-dev/kagent/go/core/internal/version.BuildDate=#{time.strftime("%Y-%m-%d")}
      ]
      system "go", "build", *std_go_args(ldflags:), "./core/cli/cmd/kagent"
    end

    generate_completions_from_executable(bin/"kagent", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kagent version")

    (testpath/"config.yaml").write <<~YAML
      kagent_url: http://localhost:#{free_port}
      namespace: kagent
      output_format: table
      timeout: 5m0s
    YAML

    assert_match 'unknown field "kagent_url"',
      shell_output("#{bin}/kagent config validate --config config.yaml 2>&1", 1)
  end
end
