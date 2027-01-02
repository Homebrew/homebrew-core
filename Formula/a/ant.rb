class Ant < Formula
  desc "Java build tool"
  homepage "https://ant.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=ant/binaries/apache-ant-1.10.18-bin.tar.xz"
  mirror "https://archive.apache.org/dist/ant/binaries/apache-ant-1.10.18-bin.tar.xz"
  sha256 "e03e4f4047b51ea0164dfdfa7827dce267b6e033bac1387241731ca037bda7b9"
  license "Apache-2.0"
  compatibility_version 1
  head "https://git-wip-us.apache.org/repos/asf/ant.git", branch: "master"

  bottle do
    manifest_sha256 "b8b87a685dff65d93f885e3c67893386a8b69a42ef2256a1d4c245be7afd6e29"
    sha256 cellar: :any_skip_relocation, all: "b8d23835511c9f5ba4fa46fb17691a09cdce2e73ae8134679858b33afcf28d31"
  end

  depends_on "openjdk"

  resource "ivy" do
    url "https://www.apache.org/dyn/closer.lua?path=ant/ivy/2.5.3/apache-ivy-2.5.3-bin.tar.gz"
    mirror "https://archive.apache.org/dist/ant/ivy/2.5.3/apache-ivy-2.5.3-bin.tar.gz"
    sha256 "3d41e45021b84089e37329ede433e3ca20943cb1be0235390b6ddf4a919a85af"

    livecheck do
      url "https://raw.githubusercontent.com/apache/ant/refs/tags/rel/#{LATEST_VERSION}/lib/libraries.properties"
      regex(/^ivy\.version=v?(\d+(?:\.\d+)+)$/i)
    end
  end

  resource "bcel" do
    url "https://www.apache.org/dyn/closer.lua?path=commons/bcel/binaries/bcel-6.12.0-bin.tar.gz"
    mirror "https://archive.apache.org/dist/commons/bcel/binaries/bcel-6.12.0-bin.tar.gz"
    sha256 "e9d838da3fc4c20c4891de35e87f0fe0f7fd69b79053202338ee14402cd697bd"

    livecheck do
      url "https://raw.githubusercontent.com/apache/ant/refs/tags/rel/#{LATEST_VERSION}/lib/libraries.properties"
      regex(/^bcel\.version=v?(\d+(?:\.\d+)+)$/i)
    end
  end

  deny_network_access!

  def install
    rm Dir["bin/*.{bat,cmd,dll,exe}"]

    libexec.install Dir["*"]
    bin.install_symlink libexec.glob("bin/*")
    rm bin/"ant"
    (bin/"ant").write <<~SHELL
      #!/bin/bash
      JAVA_HOME="${JAVA_HOME:-#{formula_opt_prefix("openjdk")}}" exec "#{libexec}/bin/ant" -lib #{HOMEBREW_PREFIX}/share/ant "$@"
    SHELL

    resource("ivy").stage do
      (libexec/"lib").install Dir["ivy-*.jar"]
    end

    resource("bcel").stage do
      bcel_version = resource("bcel").version
      (libexec/"lib").install "bcel-#{bcel_version}.jar"

      # Ensure bcel jar is readable by world, see https://github.com/Homebrew/homebrew-core/issues/203905
      # Fixed upstream in https://github.com/apache/commons-bcel/commit/3afa84f8cc19e56ea550ae743ce0693f4c7d8ec5,
      # remove on next update of bcel resource.
      chmod 0644, libexec/"lib/bcel-#{bcel_version}.jar"
    end
  end

  test do
    (testpath/"build.xml").write <<~XML
      <project name="HomebrewTest" basedir=".">
        <property name="src" location="src"/>
        <property name="build" location="build"/>
        <target name="init">
          <mkdir dir="${build}"/>
        </target>
        <target name="compile" depends="init">
          <javac srcdir="${src}" destdir="${build}"/>
        </target>
      </project>
    XML

    (testpath/"src/main/java/org/homebrew/AntTest.java").write <<~JAVA
      package org.homebrew;
      public class AntTest {
        public static void main(String[] args) {
          System.out.println("Testing Ant with Homebrew!");
        }
      }
    JAVA

    system bin/"ant", "compile"
  end
end
