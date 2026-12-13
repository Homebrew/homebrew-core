class Vnu < Formula
  desc "Nu Markup Checker: command-line and server HTML validator"
  homepage "https://validator.github.io/validator/"
  url "https://registry.npmjs.org/vnu-jar/-/vnu-jar-26.12.12.tgz"
  sha256 "8606142813c74d6ddd2e3449cb5eec9842e7a5c21caaff317145a720a73a08ef"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "5ceef08f18ef4535e5b4027e2b3c4336cf408aa81d6a9de9c7b5e36fb6ac0f63"
    sha256 cellar: :any_skip_relocation, all: "fae09f01faaf31b29467ab875b5a6f6f75a022f7ab9697dc5b0c8609c1290f4a"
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
