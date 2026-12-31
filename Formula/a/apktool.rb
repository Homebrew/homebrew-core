class Apktool < Formula
  desc "Tool for reverse engineering 3rd party, closed, binary Android apps"
  homepage "https://apktool.org"
  url "https://github.com/iBotPeaches/Apktool/releases/download/v3.1.0/apktool_3.1.0.jar"
  sha256 "3f842b204c9f4a6ace43bf6faa67edb7d2b2f816b62c64242332d87554864713"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4ee8ac6b2ab9e24de76fc701311a3ddb0828976422051f45ea6bdc63dc333287"
    sha256 cellar: :any_skip_relocation, all: "9a376927a5c810db5be63363485bfe4fb51cd0d6774a617b5ae37522a4d55300"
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
