class Vals < Formula
  desc "Helm-like configuration values loader with support for various sources"
  homepage "https://github.com/helmfile/vals"
  url "https://github.com/helmfile/vals/archive/refs/tags/v0.52.0.tar.gz"
  sha256 "815e5582f37c45de3750f57636416fe61fc1ab795804043b19249e5f4af2369d"
  license "Apache-2.0"
  head "https://github.com/helmfile/vals.git", branch: "main"

  bottle do
    manifest_sha256 "ea22745bea3d0077c10f18501020827a762a1a53cda3e706df63dfd4df2a0628"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e7c855c595e089dc70fdb76ae99e42422972709bc38fa5971e5e14da3de69af9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "53989dfdcb7fe5ddab57facadb848c4f3caf40303701eb253965d2c5e90a43ce"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6c2878a179e437ce0082aca9d3a8fa615aae17bb952e83eac2d3ea8877af09c0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aa8c06f68d41e6c7ad6fd4a569accad5cfbdf1503317ef71f56a0d94e49f16c0"
    sha256 cellar: :any,                 x86_64_linux:      "1811ba96983904ba3b218fd920ea2531e413bca1b02477e82c8c001ba99b2393"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version} -X main.commit=#{tap.user}"), "./cmd/vals"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vals version")

    (testpath/"test.yaml").write <<~YAML
      foo: "bar"
    YAML
    output = shell_output("#{bin}/vals eval -f test.yaml")
    assert_match "foo: bar", output

    (testpath/"secret.yaml").write <<~YAML
      apiVersion: v1
      kind: Secret
      metadata:
        name: test-secret
      data:
        username: dGVzdC11c2Vy # base64 encoded "test-user"
        password: dGVzdC1wYXNz # base64 encoded "test-pass"
    YAML

    output = shell_output("#{bin}/vals ksdecode -f secret.yaml")
    assert_match "stringData", output
    assert_match "username: test-user", output
    assert_match "password: test-pass", output
  end
end
