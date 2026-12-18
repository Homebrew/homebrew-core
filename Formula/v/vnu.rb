class Vnu < Formula
  desc "Nu Markup Checker: command-line and server HTML validator"
  homepage "https://validator.github.io/validator/"
  url "https://registry.npmjs.org/vnu-jar/-/vnu-jar-26.12.17.tgz"
  sha256 "6324c35e754cbbb09ce3b16f3ddc304fd7a3589a9f0df4a0d4d2cf211468862c"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "f7b9e9b4afe947cb2da37c8438b70a6fafc56749e977c251830a01e9ab166970"
    sha256 cellar: :any_skip_relocation, all: "fb3cb868eb279bea4f26c9ad0be34eda49a9cdcc9a561e268cd5a1a93a401e34"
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
