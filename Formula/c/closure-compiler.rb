class ClosureCompiler < Formula
  desc "JavaScript optimizing compiler"
  homepage "https://developers.google.com/closure/compiler"
  url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/v20261201/closure-compiler-v20261201.jar"
  sha256 "3926f3c93ae5f65a17666f03e20491fd8e9acc5763ed8e81814565d888310ee8"
  license "Apache-2.0"

  livecheck do
    url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/"
    regex(/href=.*?v?(\d{8})/i)
  end

  bottle do
    manifest_sha256 "bcb6ed304e7788e34ce11f3e0eec3ac245e5cb40ad3c19322bee2ceec1849cb8"
    sha256 cellar: :any_skip_relocation, all: "65fa135b63b4d9d8c2eed3e5e822d0d9a8f5bc7242b05f7b7939bc8a02a5043c"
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
