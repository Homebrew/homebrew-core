class Jsonschema2pojo < Formula
  desc "Generates Java types from JSON Schema (or example JSON)"
  homepage "https://www.jsonschema2pojo.org/"
  url "https://github.com/joelittlejohn/jsonschema2pojo/releases/download/jsonschema2pojo-1.3.4/jsonschema2pojo-1.3.4.tar.gz"
  sha256 "37aa3533282b43ef0a20a0f96d482c85d9ef3197214e58565c5a9eaeea411c60"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/jsonschema2pojo[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fb988fbe25a4eb7cea4ce5c81a74dbd7932eb01ffd3e781413f12f0ea9814c42"
    sha256 cellar: :any_skip_relocation, all: "80c19f0d26f831d0cce16473f9ded54c38e24802b08f21879cf4a29555b9ae8e"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "jsonschema2pojo-#{version}-javadoc.jar", "lib"
    bin.write_jar_script libexec/"lib/jsonschema2pojo-cli-#{version}.jar", "jsonschema2pojo"
  end

  test do
    (testpath/"src/jsonschema.json").write <<~JSON
      {
        "type":"object",
        "properties": {
          "foo": {
            "type": "string"
          },
          "bar": {
            "type": "integer"
          },
          "baz": {
            "type": "boolean"
          }
        }
      }
    JSON
    system bin/"jsonschema2pojo", "-s", "src", "-t", testpath
    assert_path_exists testpath/"Jsonschema.java", "Failed to generate Jsonschema.java"
  end
end
