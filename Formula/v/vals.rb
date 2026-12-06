class Vals < Formula
  desc "Helm-like configuration values loader with support for various sources"
  homepage "https://github.com/helmfile/vals"
  url "https://github.com/helmfile/vals/archive/refs/tags/v0.53.0.tar.gz"
  sha256 "bb97d5c021ce02940f5f05f3f732532e6d7819ec05bc8a189ff0ed3d3a55188f"
  license "Apache-2.0"
  head "https://github.com/helmfile/vals.git", branch: "main"

  bottle do
    manifest_sha256 "6e41fd61b0b77fa0d448a45b4a25713af693659742e408443856361ef7a65129"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a3658fa9ca228af7cf3c3f4797cb8b0d06dac463b835392bae2c7a8a03afbd7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fef08098626981329e4135c3ea35942971f118237df8d23e3ca2aeb029ab4d50"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "41a1848fab14d338e0bd5f1bca2281d3e87c8127b6d7338494003fd509a40452"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0c35ee738b987a778a28a7aeb6820d85e5923acb370d6849e6e07aeaaa389c32"
    sha256 cellar: :any,                 x86_64_linux:      "385bd44e511790b26081d14b28b85f1b2d835abacc55886c451e98ee8fa91f9d"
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
