class KubectlCnpg < Formula
  desc "CloudNativePG plugin for kubectl"
  homepage "https://cloudnative-pg.io/"
  url "https://github.com/cloudnative-pg/cloudnative-pg.git",
      tag:      "v1.31.0",
      revision: "54fbfc4b2140883a972342df6242966cdf62049e"
  license "Apache-2.0"
  head "https://github.com/cloudnative-pg/cloudnative-pg.git", branch: "main"

  bottle do
    manifest_sha256 "5313356b59895280951b73278d5e016a4831993084c0b80f0e9e7d4517d9af08"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "beb7608c92705c08ed4516573a9235a22619b4b4178cfa31d02df79d1f210e79"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d2b602629d540796ce47448e9dc6c3048c765f587ae415414e285d4d2b72e636"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "761a3224c466700a7dc9b58ab37655efe7cdd8cc8198042df6eefaa87e1dbf9e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4be50ea0a4c4320306c079cbbe667b9db696aef731d62f1e39fdeb162e1eea3c"
    sha256 cellar: :any,                 x86_64_linux:      "9abbc842f7ca1f04790291bb41acbd88b7f4897f2ffc6bb3fd9f37fe534cc5ec"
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
