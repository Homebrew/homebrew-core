class Kagent < Formula
  desc "Kubernetes native framework for building AI agents"
  homepage "https://kagent.dev"
  url "https://github.com/kagent-dev/kagent/archive/refs/tags/v1.0.2.tar.gz"
  sha256 "a59f9e237dee1689ae852efedef47b52c7607978443c060fe2eb207a820dccae"
  license "Apache-2.0"
  head "https://github.com/kagent-dev/kagent.git", branch: "main"

  bottle do
    manifest_sha256 "ce9705e7a285040b294fc4c61f1468289b9a8ac943e8374b50317a21e2a5db41"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed5513be9dad3166e6483999fac1cf906505bc7ac9348e039aae1f2aefdfafc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8821e065d0ad89fdb2eebd5931496236b2e5f2ac6f2218a0be5355eb3022532a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "74f2d718c06fcc7c7af9e0bb7c5ffbfb3eb7d13687502ab1e6153970d2ace7cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "348da4980901c04e0d4999014f4e6b3e6f215a29f97fd18a5e4e50f440bfdb13"
    sha256 cellar: :any,                 x86_64_linux:      "987d05dd89db1189f4b7cde669f8b05e2f400e3201a22b20cc44cf1b487c33c5"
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
