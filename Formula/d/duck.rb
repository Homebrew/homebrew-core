class Duck < Formula
  desc "Command-line interface for Cyberduck (a multi-protocol file transfer tool)"
  homepage "https://duck.sh/"
  url "https://github.com/iterate-ch/cyberduck/archive/refs/tags/release-9-6-0.tar.gz"
  version "9.6.0.46406"
  sha256 "5f7e04a2c3ca32f7d35069f4d53b7d424f8b8f31936656fb6df68a011f21ff02"
  license "GPL-3.0-only"
  head "https://github.com/iterate-ch/cyberduck.git", branch: "master"

  livecheck do
    url "https://version.cyberduck.io/changelog.rss"
    regex(/Cyberduck[._-]v?(\d+(?:\.\d+)+)\.zip/i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "07567d9483ed19359af6f289dd86832ca23b69dce79be8b103c1e98895c8bf81"
    sha256 cellar: :any, arm64_golden_gate: "d1b4fa4464ab9db587b0b9b6da38012af08d61963fe21d4143a9b137f82bb987"
    sha256 cellar: :any, arm64_tahoe:       "b7febceeea6a50e7976c10fed24eb8f8231ec871b0a0306e20f377ae09e1659a"
    sha256 cellar: :any, arm64_sequoia:     "c4598837c09438d328ca8a3cb4a79db36e3d2ac29bcae607b0145e39fe4132a1"
    sha256 cellar: :any, arm64_linux:       "66c1b771f99c36eefb9852f0d2f7a8ee9fc1f38f707a599b0db2d6d02ffb3571"
    sha256 cellar: :any, x86_64_linux:      "4381fe1fcf8a18605401ac1c6a15336fc59e982363fb30b41bb6237392bbc3c6"
  end

  depends_on "ant" => :build
  depends_on "maven" => :build
  depends_on "pkgconf" => :build
  depends_on "openjdk"

  uses_from_macos "libffi", since: :monterey # Uses `FFI_BAD_ARGTYPE`.

  on_macos do
    depends_on xcode: ["13.1", :build]
  end

  on_linux do
    depends_on "alsa-lib"
    depends_on "freetype"
    depends_on "giflib"
    depends_on "harfbuzz"
    depends_on "jpeg-turbo"
    depends_on "libpng"
    depends_on "libx11"
    depends_on "libxext"
    depends_on "libxi"
    depends_on "libxrender"
    depends_on "libxtst"
    depends_on "little-cms2"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "duckscript", because: "both install `duck` binaries"

  resource "jna" do
    url "https://github.com/java-native-access/jna/archive/refs/tags/5.19.1.tar.gz"
    sha256 "33a9e27b5a6eaa024bb117325392d1ccba7ca63f95d201230ad7c33d60f54c23"
  end

  resource "rococoa" do
    url "https://github.com/iterate-ch/rococoa/archive/refs/tags/0.10.0.tar.gz"
    sha256 "8ce789a7b27c37ed37dcb6517b76de8eee144bf7269c3c645d791f21c20a3046"
  end

  resource "JavaNativeFoundation" do
    url "https://github.com/apple/openjdk/archive/refs/tags/iTunesOpenJDK-1014.0.2.12.1.tar.gz"
    sha256 "e8556a73ea36c75953078dfc1bafc9960e64593bc01e733bc772d2e6b519fd4a"
  end

  # Skip the build number plugin needing `.git` and the unused Linux rpm/deb packages
  patch :DATA

  def install
    # Consider creating a formula for this if other formulae need the same library
    resource("jna").stage do
      os = if OS.mac?
        inreplace "native/Makefile" do |s|
          libffi_libdir = if MacOS.version >= :monterey
            MacOS.sdk_path/"usr/lib"
          else
            formula_opt_lib("libffi")
          end
          # Add linker flags for libffi because Makefile call to pkg-config doesn't seem to work properly.
          s.change_make_var! "LIBS", "-L#{libffi_libdir} -lffi"
          library_var = s.get_make_var("LIBRARY")
          # Force shared library to have dylib extension on macOS instead of jnilib
          s.change_make_var! "LIBRARY", library_var.sub("JNISFX", "LIBSFX")
        end

        "mac"
      else
        OS.kernel_name
      end

      # Don't include directory with JNA headers in zip archive.  If we don't do this, they will be deleted
      # and the zip archive has to be extracted to get them. TODO: ask upstream to provide an option to
      # disable the zip file generation entirely.
      inreplace "build.xml",
                "<zipfileset dir=\"build/headers\" prefix=\"build-package-${os.prefix}-${jni.version}/headers\" />",
                ""

      system "ant", "-Dbuild.os.name=#{os}",
                    "-Dbuild.os.arch=#{Hardware::CPU.arch}",
                    "-Ddynlink.native=true",
                    "-DCC=#{ENV.cc}",
                    "native-build-package"

      cd "build" do
        ENV.deparallelize
        ENV["JAVA_HOME"] = Language::Java.java_home(Formula["openjdk"].version.major.to_s)

        inreplace "build.sh" do |s|
          # Fix zip error on macOS because libjnidispatch.dylib is not in file list
          s.gsub! "libjnidispatch.so", "libjnidispatch.so libjnidispatch.dylib" if OS.mac?
          # Fix relative path in build script, which is designed to be run out extracted zip archive
          s.gsub! "cd native", "cd ../native"
        end

        system "sh", "build.sh"
        buildpath.install shared_library("libjnidispatch")
      end
    end

    resource("JavaNativeFoundation").stage do
      next unless OS.mac?

      cd "apple/JavaNativeFoundation" do
        xcodebuild "VALID_ARCHS=#{Hardware::CPU.arch}",
                   "MACOSX_DEPLOYMENT_TARGET=#{MacOS.version}", # Xcode 27 rejects the project's 10.14 target
                   "OTHER_LDFLAGS=-headerpad_max_install_names",
                   "OTHER_CFLAGS=-Wno-strict-prototypes", # Workaround for Xcode 14.3
                   "-project", "JavaNativeFoundation.xcodeproj"
        buildpath.install "build/Release/JavaNativeFoundation.framework"
      end
    end

    resource("rococoa").stage do
      next unless OS.mac?

      # Set MACOSX_DEPLOYMENT_TARGET to avoid linker errors when building rococoa.
      xcconfig = buildpath/"Overrides.xcconfig"
      xcconfig.write <<~EOS
        OTHER_LDFLAGS = -headerpad_max_install_names
        VALID_ARCHS=#{Hardware::CPU.arch}
        MACOSX_DEPLOYMENT_TARGET=#{MacOS.version}
      EOS
      ENV["XCODE_XCCONFIG_FILE"] = xcconfig

      cd "rococoa/rococoa-core" do
        xcodebuild "VALID_ARCHS=#{Hardware::CPU.arch}", "-project", "rococoa.xcodeproj"
        buildpath.install shared_library("build/Release/librococoa")
      end
    end

    os = if OS.mac?
      "osx"
    else
      OS.kernel_name.downcase
    end

    revision = version.to_s.rpartition(".").last
    args = %W[-DskipTests -Dconfiguration=default -Dgit.commitsCount=#{revision} --projects cli/#{os} --also-make]
    # The `installer` profile building `duck.bundle` is only activated with `CI` set
    args << "-Pinstaller" if OS.mac?
    system "mvn", "verify", *args

    libdir, bindir = if OS.mac?
      %w[Contents/Frameworks Contents/MacOS]
    else
      %w[lib/app bin]
    end.map { |dir| libexec/dir }

    if OS.mac?
      libexec.install Dir["cli/osx/target/duck.bundle/*"]
      deuniversalize_machos libdir/"libjansi.jnilib"

      # Remove the `*.tbd` files. They're not needed, and they cause codesigning issues.
      buildpath.glob("JavaNativeFoundation.framework/**/JavaNativeFoundation.tbd").map(&:unlink)
      rm_r(libdir/"JavaNativeFoundation.framework")
      libdir.install buildpath/"JavaNativeFoundation.framework"

      rm libdir/shared_library("librococoa")
      libdir.install buildpath/shared_library("librococoa")

      # Replace runtime with already installed dependency
      rm_r libexec/"Contents/PlugIns/Runtime.jre"
      ln_s Formula["openjdk"].libexec/"openjdk.jdk", libexec/"Contents/PlugIns/Runtime.jre"
    else
      libexec.install Dir["cli/linux/target/default/duck/*"]
    end

    rm libdir/shared_library("libjnidispatch")
    libdir.install buildpath/shared_library("libjnidispatch")
    bin.install_symlink "#{bindir}/duck" => "duck"
  end

  test do
    test_url = "https://www.mirrorservice.org/sites/ftp.gnu.org/gnu/wget/wget-1.19.4.tar.gz"
    system bin/"duck", "--download", test_url, testpath/"test"
    assert_equal "93fb96b0f48a20ff5be0d9d9d3c4a986b469cb853131f9d5fe4cc9cecbc8b5b5", (testpath/"test").sha256
  end
end

__END__
--- a/pom.xml
+++ b/pom.xml
@@ -844,6 +844,7 @@
                 <configuration>
                     <repositoryDirectory>${main.basedir}</repositoryDirectory>
                     <runOnlyAtExecutionRoot>false</runOnlyAtExecutionRoot>
+                    <skip>true</skip>
                 </configuration>
             </plugin>
             <plugin>
--- a/cli/linux/build.xml
+++ b/cli/linux/build.xml
@@ -51,12 +51,6 @@
         <copy file="${setup}/deb/duck.postrm" tofile="${build.resources}/postrm"/>
         <copy file="${license}" tofile="${build.resources}/copyright"/>
         <antcall target="jpackage">
-            <param name="type" value="rpm"/>
-        </antcall>
-        <antcall target="jpackage">
-            <param name="type" value="deb"/>
-        </antcall>
-        <antcall target="jpackage">
             <param name="type" value="app-image"/>
         </antcall>
     </target>
