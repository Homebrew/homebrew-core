class Checkstyle < Formula
  desc "Check Java source against a coding standard"
  homepage "https://checkstyle.sourceforge.io/"
  url "https://github.com/checkstyle/checkstyle/releases/download/checkstyle-14.6.0/checkstyle-14.6.0-all.jar"
  sha256 "4d412c8a0e3f20bd050ff7fa9e402ec18465daf7d67de5c466ddd9591e910891"
  license "LGPL-2.1-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "53a5ef6796faf812676dbfee5010cf9b905cbd3e2a74087d7cc8daa2beee643e"
    sha256 cellar: :any_skip_relocation, all: "32884759a27a49e726b13c2d3a6fe6a72e6a16f80df8600d91f8a6994f36e572"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install "checkstyle-#{version}-all.jar"
    bin.write_jar_script libexec/"checkstyle-#{version}-all.jar", "checkstyle"
  end

  test do
    path = testpath/"foo.java"
    path.write "public class Foo{ }\n"

    output = shell_output("#{bin}/checkstyle -c /sun_checks.xml #{path}", 2)
    errors = output.lines.select { |line| line.start_with?("[ERROR] #{path}") }
    assert_match "#{path}:1:17: '{' is not preceded with whitespace.", errors.join(" ")
    assert_equal errors.size, $CHILD_STATUS.exitstatus
  end
end
