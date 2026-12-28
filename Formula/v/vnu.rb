class Vnu < Formula
  desc "Nu Markup Checker: command-line and server HTML validator"
  homepage "https://validator.github.io/validator/"
  url "https://registry.npmjs.org/vnu-jar/-/vnu-jar-26.12.22.tgz"
  sha256 "1350f94d396a5efef624a887a7292737e37eb9b68fcdb4e09fcd32eec4ee984f"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "0df58ffe27814df16f437819166996b42f80e15db1e18b484972c957781848db"
    sha256 cellar: :any_skip_relocation, all: "cf5f851c60e37f4bb8562ff566904ca1194a882c3d1c452cced7a062ea412d29"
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
