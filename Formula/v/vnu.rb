class Vnu < Formula
  desc "Nu Markup Checker: command-line and server HTML validator"
  homepage "https://validator.github.io/validator/"
  url "https://registry.npmjs.org/vnu-jar/-/vnu-jar-27.1.1.tgz"
  sha256 "d510d806455e767bcb674dffec1105eb3064721fb6e412f2e4950d44cdd77f75"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "043ec72944ed6bd905d5c2a43344e8eeeeabc951c7f9d57b963b9b87b0360b5b"
    sha256 cellar: :any_skip_relocation, all: "4e52cec4860a0ab3e1cfba4f8ab1387d478b60ce73af8fe33510d2f253ea4058"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "build/dist/vnu.jar"
    bin.write_jar_script libexec/"vnu.jar", "vnu"
  end

  test do
    (testpath/"index.html").write <<~HTML
      <!DOCTYPE html>
      <html>
      <head>
        <title>hi</title>
      </head>
      <body>
      </body>
      </html>
    HTML
    system bin/"vnu", testpath/"index.html"
  end
end
