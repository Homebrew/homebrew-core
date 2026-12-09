class ClosureCompiler < Formula
  desc "JavaScript optimizing compiler"
  homepage "https://developers.google.com/closure/compiler"
  url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/v20261208/closure-compiler-v20261208.jar"
  sha256 "dd4d6c1a8296354b146a15b98e80a8fcd3e0035e9e58f19fedbc4b20aef0f377"
  license "Apache-2.0"

  livecheck do
    url "https://repo.maven.apache.org/maven2/com/google/javascript/closure-compiler/"
    regex(/href=.*?v?(\d{8})/i)
  end

  bottle do
    manifest_sha256 "b73413b3ca524e23ff6eaaf386c316815e29c3e7aa5a4c5079f0862366c27a5e"
    sha256 cellar: :any_skip_relocation, all: "22a8461018855e5649e901a156a2ce9df5d6b7cb93634bade514f3f5aeacc211"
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
