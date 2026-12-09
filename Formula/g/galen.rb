class Galen < Formula
  desc "Automated testing of look and feel for responsive websites"
  homepage "https://galenframework.com/"
  url "https://github.com/galenframework/galen/releases/download/galen-2.4.4/galen-bin-2.4.4.zip"
  sha256 "b89ed0ccef4e5ea310563ab3220965f72d5fc182e89e6faadf44780f1c43b88d"
  license "Apache-2.0"
  revision 1

  bottle do
    rebuild 1
    manifest_sha256 "7093ab4a95a81b244eb5746cda7d548cf42c0d4f8a0783707eaef6a98fc5a05a"
    sha256 cellar: :any_skip_relocation, all: "1a79c5f2fde4af91e79d29b711b7966e63c07c0d59f97ad4845cd49bac3e54d8"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "galen.jar"
    (bin/"galen").write <<~SH
      #!/bin/sh
      set -e
      exec "#{formula_opt_bin("openjdk")}/java" -cp "#{libexec}/galen.jar:lib/*:libs/*" com.galenframework.GalenMain "$@"
    SH
  end

  test do
    assert_match "Version: #{version}", shell_output("#{bin}/galen -v")
  end
end
