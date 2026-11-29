class Kubelogin < Formula
  desc "OpenID Connect authentication plugin for kubectl"
  homepage "https://github.com/int128/kubelogin"
  url "https://github.com/int128/kubelogin/archive/refs/tags/v1.36.5.tar.gz"
  sha256 "c22864749dfc7d299ec18bead6e32501de6f278fcb0d82781feb63d65f3d80ed"
  license "Apache-2.0"
  head "https://github.com/int128/kubelogin.git", branch: "master"

  bottle do
    manifest_sha256 "2136a215abb64a57008a382780a234bc39ec96afdb11222e69b5f8eda5d6759b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e3df0b24e35f46fb69ab5a36b3f58391c5ec6ab3431c5651c70d2a188e1acb07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e3df0b24e35f46fb69ab5a36b3f58391c5ec6ab3431c5651c70d2a188e1acb07"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3df0b24e35f46fb69ab5a36b3f58391c5ec6ab3431c5651c70d2a188e1acb07"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44d69d1464a24aa8a75724d3aa2c7d2c93f0f750fa44f1ce3415c9c2eedf9834"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "69ffa49d5f5baadcf2cdec61e0a01b8501dc0214b5a2916152bbf044fb456f69"
  end

  depends_on "go" => :build
  depends_on "kubernetes-cli" => :test

  # `test do` block performs OIDC discovery against samples.auth0.com
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"kubectl-oidc_login")

    generate_completions_from_executable(bin/"kubectl-oidc_login", shell_parameter_format: :cobra)
  end

  test do
    version_output = shell_output("#{bin}/kubectl-oidc_login --version")
    assert_match version.to_s, version_output

    assert_equal version_output, shell_output("kubectl oidc-login --version")

    # Connect to non-existant OIDC endpoint
    get_token_output = shell_output("kubectl oidc-login get-token " \
                                    "--oidc-issuer-url=https://fake.domain.invalid/ " \
                                    "--oidc-client-id=test-invalid" \
                                    "--skip-open-browser 2>&1 || :")
    assert_match "fake.domain.invalid/.well-known/openid-configuration", get_token_output
    assert_match "no such host", get_token_output

    # Connect to real test OIDC endpoint, with invalid client-id
    # This is a public test server: https://openidconnect.net
    get_token_output = shell_output("kubectl oidc-login get-token " \
                                    "--oidc-issuer-url=https://samples.auth0.com/ " \
                                    "--oidc-client-id=test-invalid " \
                                    "--skip-open-browser --authentication-timeout-sec 1 2>&1 || :")
    assert_match "Please visit the following URL in your browser: http://localhost", get_token_output
    assert_match "authorization error: context deadline exceeded", get_token_output
  end
end
