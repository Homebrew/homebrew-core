class Vals < Formula
  desc "Helm-like configuration values loader with support for various sources"
  homepage "https://github.com/helmfile/vals"
  url "https://github.com/helmfile/vals/archive/refs/tags/v0.54.0.tar.gz"
  sha256 "ac1d6332cb4f80090eda39a21cb49cd8719ce54f04e2960db2ff984956709057"
  license "Apache-2.0"
  head "https://github.com/helmfile/vals.git", branch: "main"

  bottle do
    manifest_sha256 "5d4b5d6a8516e61341b2f01f20e512112d5ae31495db3053ffc1de162fc2dc78"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21cc6634a06c5c209c5e8554176a4513c73aa538e371a68b688121281ea32783"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f94b14535f9a5e918731c27384f24bb3fae884dfba96f73a434387596362ccf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "56a286315c630f04d0bf2899f6fb982580badafa43cd4430d9df6c53459b604c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "da4cf573a10e6bd15578219ce920922203bf5a783caae0ea8e2633625755ac5e"
    sha256 cellar: :any,                 x86_64_linux:      "4ae9646fa587f6a4a0a101b77dbed0e84264240556506d99ea0739f5aef25540"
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
