class ClosureCompiler < Formula
  desc "JavaScript optimizing compiler"
  homepage "https://developers.google.com/closure/compiler"
  url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/v20261207/closure-compiler-v20261207.jar"
  sha256 "400d1efa48896ed65af3b5c4480cc66462204042872481cee6a5543255de2a68"
  license "Apache-2.0"

  livecheck do
    url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/"
    regex(/href=.*?v?(\d{8})/i)
  end

  bottle do
    manifest_sha256 "f7b3d351512dc9ad9f0e553b95775b256d325cedd1fe15a6dec35160f2e944f8"
    sha256 cellar: :any_skip_relocation, all: "262d02fc3591738ff4088f1c813bc70fe7663bb40ff0bd806eabc1ed5c3b53eb"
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
