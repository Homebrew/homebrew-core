class Jruby < Formula
  desc "Ruby implementation in pure Java"
  homepage "https://www.jruby.org/"
  url "https://search.maven.org/remotecontent?filepath=org/jruby/jruby-dist/10.1.3.1/jruby-dist-10.1.3.1-src.zip"
  sha256 "9ff3566481d109d841eef07a1b82bb61d878285bb0c9ca20db6c3c5a49f374e4"
  license any_of: ["EPL-2.0", "GPL-2.0-only", "LGPL-2.1-only"]

  livecheck do
    url "https://www.jruby.org/download"
    regex(%r{href=.*?/jruby-dist[._-]v?(\d+(?:\.\d+)+)-bin\.t}i)
  end

  bottle do
    manifest_sha256 "7f7fc1f06c06c8a888aa3d9567e54db38290bda804fbf01028b0779aa3b4276d"
    sha256 cellar: :any, arm64_golden_gate: "6a1f63f649053b7df5651a028000ea45bcf54c5100ce0feb56286261e88964bc"
    sha256 cellar: :any, arm64_tahoe:       "fa6ee8434741da5f04281c5ddc032da598dde735dc90a1f78561dc5e4689d0bb"
    sha256 cellar: :any, arm64_sequoia:     "02f0a689f9ce1d3d5b15a2359f61b663ee884818fad93d7bc8552ff34efc18ad"
    sha256 cellar: :any, arm64_linux:       "9660e24561132dcd87086b5c418529d4a8f743cf25a5249f9d606e0aa1610836"
    sha256 cellar: :any, x86_64_linux:      "2ed62b4ac6b890a378f62151083474e62091a1f4c07ce52e2e6d990eea6c47df"
  end

  depends_on "ant" => :build # for jffi
  depends_on "maven" => :build
  depends_on "pkgconf" => :build # for jffi
  depends_on "ruby" => :build # only used to detect conflicts

  depends_on "libfixposix" => :no_linkage
  depends_on "openjdk"

  uses_from_macos "libffi" # for jffi

  resource "jffi" do
    url "https://github.com/jnr/jffi/archive/refs/tags/jffi-1.4.7.tar.gz"
    sha256 "be9b8369acac1baa1b08872ecfd64c7d8fe00206ad65bca830881edbb3293e52"

    livecheck do
      url "https://raw.githubusercontent.com/jruby/jruby/refs/tags/#{LATEST_VERSION}/pom.xml"
      strategy :xml do |xml|
        xml.get_elements("//properties/jffi.version").map(&:text)
      end
    end
  end

  # Backport fix for rdoc download
  patch do
    url "https://github.com/jruby/jruby/commit/c33f0a394f688311a3ee55436dfd7e41014b85ca.patch?full_index=1"
    sha256 "90e4f815e730f00cdd1ade7011270f1c4d670a2b892e203ec0615c21fafe5a9f"
    type :backport
  end
  patch do
    url "https://github.com/jruby/jruby/commit/fb4ce71f0ada61ad8418b9bfedc34d1d67ac3073.patch?full_index=1"
    sha256 "11d7184b9e1076c1d0b85a635924de8f96294b1031d1bc12e0d9a85f55e4d88f"
    type :backport
  end

  # Unable to get `mvn dependency:go-offline` to fetch dependencies needed by jffi `mvn package`
  allow_network_access! [:build, :test]

  def install
    jffi_version = Version.new(File.read("pom.xml")[/<jffi\.version>([\d.]+)</i, 1])
    resource("jffi").stage do |r|
      odie "Need jffi version #{jffi_version}!" if r.version != jffi_version

      # Remove pre-built binaries and bundled libffi
      rm(Dir["archive/*"])
      rm_r("jni/libffi")
      ENV["LIBFFI_LIBS"] = if OS.mac?
        MacOS.sdk_for_formula(self).path/"usr/lib/libffi.tbd"
      else
        formula_opt_lib("libffi")/shared_library("libffi")
      end

      # Avoid building universal binaries. Cannot use change_make_var! due to indentation
      inreplace "jni/GNUmakefile", "ARCHES = x86_64 arm64", "ARCHES = #{Hardware::CPU.arch}"

      # Compile the sun.misc.Unsafe-using class with -source/-target (like jffi 1.3)
      inreplace "pom.xml" do |s|
        s.gsub!(%r{<configuration>(\s+)<jdkToolchain>\s+<version>8</version>\s+</jdkToolchain>},
                "<configuration combine.self=\"override\">\\1<source>8</source>\\1<target>8</target>")
      end

      system "ant", "-Duse.system.libffi=1", "jar"
      system "ant", "-Duse.system.libffi=1", "archive-platform-jar"
      # jnr-parent sets `maven.compiler.release` to 8, which hides `sun.misc` from the class above.
      # Javadoc is not needed and fails without that release value.
      system "mvn", "package", "-Dmaven.compiler.release=", "-Dmaven.javadoc.skip=true"

      # Install JARs into local repository to be used by Maven when building JRuby
      system "mvn", "install:install-file", "-Dfile=target/jffi-#{r.version}.jar"
      system "mvn", "install:install-file", "-Dfile=target/jffi-#{r.version}-native.jar",
                                            "-DgroupId=com.github.jnr",
                                            "-DartifactId=jffi",
                                            "-Dpackaging=jar",
                                            "-Dversion=#{r.version}",
                                            "-Dclassifier=native"
    end

    system "mvn", "-Pdist"
    libexec.mkpath
    tarball = "maven/jruby-dist/target/jruby-dist-#{version}-bin.tar.gz"
    system "tar", "--extract", "--file", tarball, "--directory", libexec, "--strip-components=1"

    # Make sure locally built copy was used by checking there is a single library
    jni_libs = libexec.glob("lib/jni/**/*jffi*").select(&:file?)
    odie "Expected single jffi library but found:\n  #{jni_libs.join("\n  ")}." unless jni_libs.one?

    # Remove Windows files and ffi-binary-libfixposix gem (pre-built libfixposix)
    rm libexec.glob("bin/*.{bat,dll,exe}")
    rm libexec/"lib/ruby/stdlib/libfixposix/binary.rb"
    rm_r libexec/"lib/ruby/stdlib/libfixposix/binary"

    # Expose commands on PATH but prefix a 'j' on any that conflict with Ruby
    bin.install libexec.glob("bin/*")
    bin.env_script_all_files libexec/"bin", Language::Java.overridable_java_home_env
    (bin.children(false) & Formula["ruby"].bin.children(false)).each do |cmd|
      if (bin/"j#{cmd}").exist?
        rm(bin/cmd)
      else
        bin.install bin/cmd => "j#{cmd}"
      end
    end
  end

  test do
    ENV["JRUBY_JSA"] = testpath/"jruby.jsa"

    assert_equal "hello\n", shell_output("#{bin}/jruby -e 'puts :hello'")

    ENV["GEM_HOME"] = testpath
    system bin/"jgem", "install", "json"
  end
end
