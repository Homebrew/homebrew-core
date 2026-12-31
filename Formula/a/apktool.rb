class Apktool < Formula
  desc "Tool for reverse engineering 3rd party, closed, binary Android apps"
  homepage "https://apktool.org"
  url "https://github.com/iBotPeaches/Apktool/releases/download/v3.1.0/apktool_3.1.0.jar"
  sha256 "3f842b204c9f4a6ace43bf6faa67edb7d2b2f816b62c64242332d87554864713"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "5720da4a20717a91bbbefb923d0e32bcc594cd1c5bf3626b1955f4e56ee5a786"
    sha256 cellar: :any_skip_relocation, all: "91b51690e6406cf1e501e102f46fffed086b0eedab3ca0182308687a2dab11b8"
  end

  depends_on "openjdk"

  resource "homebrew-test.apk", :test do
    url "https://raw.githubusercontent.com/iBotPeaches/Apktool/v3.0.1/brut.apktool/apktool-lib/src/test/resources/issue1157/issue1157.apk"
    sha256 "b3159fd172d39c6b73d1c0f18e31ceeaf1fe25c638e8946eb1a9af9432e1fd24"
  end

  deny_network_access!

  def install
    libexec.install "apktool_#{version}.jar"
    bin.write_jar_script libexec/"apktool_#{version}.jar", "apktool"
  end

  test do
    resource("homebrew-test.apk").stage do
      system bin/"apktool", "d", "issue1157.apk"
      # apktool b doesn't work on ARM Linux
      return if OS.linux? && Hardware::CPU.arm?

      system bin/"apktool", "b", "issue1157"
      assert_path_exists "issue1157/dist/issue1157.apk"
    end
  end
end
