class OpenapiDiff < Formula
  desc "Utility for comparing two OpenAPI specifications"
  homepage "https://github.com/OpenAPITools/openapi-diff"
  url "https://github.com/OpenAPITools/openapi-diff/archive/refs/tags/2.1.8.tar.gz"
  sha256 "d3e72fe8a13f91e5ba4d4d67bf4995693396eef0479bda2d2b414016151cadf3"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "84721aa9f180daaecc3376e2b09e6cb2da7e073f37b326e9ee1ebebfe3f769a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b147db46471c8ee672388f75884923db3c246b70bde4e12ff320d6a072118738"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b147db46471c8ee672388f75884923db3c246b70bde4e12ff320d6a072118738"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b147db46471c8ee672388f75884923db3c246b70bde4e12ff320d6a072118738"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d861efef770d64f37708b0edbc3d581ce7060d3574a1244fb3b0ecbbd8d74f7e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d861efef770d64f37708b0edbc3d581ce7060d3574a1244fb3b0ecbbd8d74f7e"
  end

  depends_on "maven" => :build
  depends_on "openjdk"

  resource "homebrew-openapi-test1.yaml", :test do
    url "https://raw.githubusercontent.com/Tufin/oasdiff/8fdb99634d0f7f827810ee1ba7b23aa4ada8b124/data/openapi-test1.yaml"
    sha256 "f98cd3dc42c7d7a61c1056fa5a1bd3419b776758546cf932b03324c6c1878818"
  end

  resource "homebrew-openapi-test5.yaml", :test do
    url "https://raw.githubusercontent.com/Tufin/oasdiff/8fdb99634d0f7f827810ee1ba7b23aa4ada8b124/data/openapi-test5.yaml"
    sha256 "07e872b876df5afdc1933c2eca9ee18262aeab941dc5222c0ae58363d9eec567"
  end

  deny_network_access!

  def fetch
    ENV["JAVA_HOME"] = Language::Java.java_home

    system "mvn", "dependency:go-offline", "-Drevision=#{version}", "-pl", "cli", "-am"
  end

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home

    system "mvn", "clean", "package", "-DskipTests", "-Drevision=#{version}", "-pl", "cli", "-am"
    libexec.install "cli/target/openapi-diff-cli-#{version}-all.jar" => "openapi-diff-cli-all.jar"
    bin.write_jar_script libexec/"openapi-diff-cli-all.jar", "openapi-diff"
  end

  test do
    testpath.install resource("homebrew-openapi-test1.yaml")
    testpath.install resource("homebrew-openapi-test5.yaml")

    output = shell_output("#{bin}/openapi-diff openapi-test1.yaml openapi-test5.yaml")
    assert_includes output, "API CHANGE LOG"
    assert_includes output, "API changes broke backward compatibility"
  end
end
