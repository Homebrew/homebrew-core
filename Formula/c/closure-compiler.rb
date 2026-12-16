class ClosureCompiler < Formula
  desc "JavaScript optimizing compiler"
  homepage "https://developers.google.com/closure/compiler"
  url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/v20261215/closure-compiler-v20261215.jar"
  sha256 "aeeaa4a98e262068a946b24246b484643c18dfca681086adbc22faff6e3a5b38"
  license "Apache-2.0"

  livecheck do
    url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/"
    regex(/href=.*?v?(\d{8})/i)
  end

  bottle do
    manifest_sha256 "7fd0b60251b8e51f4870dffcd2565b5158be2e8dc609d114792a88131e2b94d6"
    sha256 cellar: :any_skip_relocation, all: "bc4b508f43bacfd99cc128689f2109d5c6b23c39146b82ac2dc44f500908cbc2"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*"]
    bin.write_jar_script libexec/"closure-compiler-v#{version}.jar", "closure-compiler"
  end

  test do
    (testpath/"test.js").write <<~JS
      (function(){
        var t = true;
        return t;
      })();
    JS
    system bin/"closure-compiler",
           "--js", testpath/"test.js",
           "--js_output_file", testpath/"out.js"
    assert_equal (testpath/"out.js").read.chomp, "(function(){return!0})();"
  end
end
