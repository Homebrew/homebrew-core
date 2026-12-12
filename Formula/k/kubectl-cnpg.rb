class KubectlCnpg < Formula
  desc "CloudNativePG plugin for kubectl"
  homepage "https://cloudnative-pg.io/"
  url "https://github.com/cloudnative-pg/cloudnative-pg.git",
      tag:      "v1.31.0",
      revision: "54fbfc4b2140883a972342df6242966cdf62049e"
  license "Apache-2.0"
  head "https://github.com/cloudnative-pg/cloudnative-pg.git", branch: "main"

  bottle do
    manifest_sha256 "15104b2b5dce50ec3b98ffac6be6203f8e09d0cee09a7d301d9b5bb32c7c74ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "42c5c94a32889ab391147b05795fb9fbbb6a8d94c1bdc65508b9cf717a656d27"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "222588a20d852f5fecb856356f2dc43c8ad0d57d967271e3fb58113482056dea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1dca49409c30c9a06c16103fb26eafd8e66100e807b14ff4713f2ad66d6a10f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "685f9c3a57086660649d0c0578f153d6dfed904de3f141eae8270fc82d59082b"
    sha256 cellar: :any,                 x86_64_linux:      "5b93613b3fb59f34f806afaa6ffa60b9a5580a3382889e9b6a5886050c6cebc5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/cloudnative-pg/cloudnative-pg/pkg/versions.buildVersion=#{version}
      -X github.com/cloudnative-pg/cloudnative-pg/pkg/versions.buildCommit=#{Utils.git_head}
      -X github.com/cloudnative-pg/cloudnative-pg/pkg/versions.buildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/kubectl-cnpg"
    generate_completions_from_executable(bin/"kubectl-cnpg", shell_parameter_format: :cobra)

    kubectl_plugin_completion = <<~SH
      #!/usr/bin/env sh
      # Call the __complete command passing it all arguments
      kubectl cnpg __complete "$@"
    SH

    (bin/"kubectl_complete-cnpg").write(kubectl_plugin_completion)
    chmod 0755, bin/"kubectl_complete-cnpg"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kubectl-cnpg version")
    assert_match "connect: connection refused", shell_output("#{bin}/kubectl-cnpg status dummy-cluster 2>&1", 1)
  end
end
