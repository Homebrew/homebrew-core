class Vnu < Formula
  desc "Nu Markup Checker: command-line and server HTML validator"
  homepage "https://validator.github.io/validator/"
  url "https://registry.npmjs.org/vnu-jar/-/vnu-jar-26.12.22.tgz"
  sha256 "1350f94d396a5efef624a887a7292737e37eb9b68fcdb4e09fcd32eec4ee984f"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "e5693e4aa724c655c8382749c58b7cdb468cf947348d1ecdba6b728338def653"
    sha256 cellar: :any_skip_relocation, all: "4a5393f5e218f438160ffa4c9ba66ffbd40797faff46a0e2f1632a25f53a29ff"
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
