class Saxon < Formula
  desc "XSLT and XQuery processor"
  homepage "https://github.com/Saxonica/Saxon-HE"
  url "https://github.com/Saxonica/Saxon-HE/releases/download/SaxonHE13-0/SaxonHE13-0J.zip"
  version "13.0"
  sha256 "4a08ac02d8ea26b769bf14274bef27b3c8bbf2557b20b7e4258d172e99638163"
  license all_of: ["BSD-3-Clause", "MIT", "MPL-2.0"]
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^SaxonHE[._-]?v?(\d+(?:[.-]\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.map do |release|
        next if release["draft"] || release["prerelease"]

        match = release["tag_name"]&.match(regex)
        next if match.blank?

        match[1]&.tr("-", ".")
      end
    end
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "a9a12a1afc69e03f0467f07e43531ca1bfab3a8b2a0d6e69ee6cb5e02ff57704"
    sha256 cellar: :any_skip_relocation, all: "2b7a415763330016dde1427ac8308a61bfe0d642b13ebeb9ad819c302adb6b37"
  end

  depends_on "openjdk"

  deny_network_access!

  def install
    libexec.install Dir["*.jar", "doc", "lib", "notices"]
    bin.write_jar_script libexec/"saxon-he-#{version.major_minor}.jar", "saxon"
    (bin/"gizmo").write <<~BASH
      #!/bin/bash
      export JAVA_HOME="#{Language::Java.overridable_java_home_env[:JAVA_HOME]}"
      exec "${JAVA_HOME}/bin/java" -cp "#{libexec}/saxon-he-#{version.major_minor}.jar" net.sf.saxon.Gizmo "$@"
    BASH
  end

  test do
    (testpath/"test.xml").write <<~XML
      <test>It works!</test>
    XML
    (testpath/"test.xsl").write <<~XML
      <xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="2.0">
        <xsl:template match="/">
          <html>
            <body>
              <p><xsl:value-of select="test"/></p>
            </body>
          </html>
        </xsl:template>
      </xsl:stylesheet>
    XML
    assert_equal <<~HTML.chop, shell_output("#{bin}/saxon test.xml test.xsl")
      <!DOCTYPE HTML>
      <html>
         <body>
            <p>It works!</p>
         </body>
      </html>
    HTML

    (testpath/"test-gizmo.txt").write "show\n"

    # Run the command and capture output
    output = shell_output("#{bin}/gizmo -s:test.xml -q:test-gizmo.txt")

    # Split output into lines
    lines = output.lines.map(&:chomp)

    assert_equal "<test>It works!</test>", lines[1]
  end
end
