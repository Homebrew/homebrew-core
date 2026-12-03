class Vnu < Formula
  desc "Nu Markup Checker: command-line and server HTML validator"
  homepage "https://validator.github.io/validator/"
  url "https://registry.npmjs.org/vnu-jar/-/vnu-jar-26.11.28.tgz"
  sha256 "1f686452591219dbe41e81c9ae66143f347036b6cf3890e0bd6a2c8201d9c3bb"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "144496b26f5aa20431b9686ff97871ee88eb92e74dc8a9c956d15a9d41ace7dd"
    sha256 cellar: :any_skip_relocation, all: "701ddd3e5d227855d31b444d2cb966b14011d30bd7927de35020c3ff2921c842"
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
