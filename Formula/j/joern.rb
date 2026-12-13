class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.708.tar.gz"
  sha256 "f9b93d21de44a5f3b3e4239fe86b535d7a4563fb2d332293f37c46e539701edb"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "e6348b703210e7a5217fff40c47309c46422384c4be5ba3723e811d18b4107e4"
    sha256                               arm64_golden_gate: "80e681571d5a26e7e19934e99b5a84fcd7e4f35d0d614e18057af4afadcaf9c1"
    sha256                               arm64_tahoe:       "4c0bd2ddd976a19045abef63f2e45feab94c8c48cc9948623a1b1c157b0e7e7c"
    sha256                               arm64_sequoia:     "0800af146af2aaf42c8d6113d7bf63a8fb031ce94b85395d4c35217f235a94ad"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "01f24861ee919d374f057324eaf47e3919a9ae7fea4128e35c27f63dcfcdeb95"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "376c66619195807d0f8913a5df0ead74178fabf065b65f0b12d575b201eedfc5"
  end

  depends_on "sbt" => :build
  depends_on "astgen"
  depends_on "coreutils"
  depends_on "openjdk@25"
  depends_on "php"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  def install
    system "sbt", "--server", "stage"

    cd "joern-cli/target/universal/stage" do
      rm(Dir["**/*.bat"])
      libexec.install Pathname.pwd.children
    end

    # Remove incompatible pre-built binaries
    os = OS.mac? ? "macos" : OS.kernel_name.downcase
    astgen_suffix = Hardware::CPU.intel? ? [os] : ["#{os}-#{Hardware::CPU.arch}", "#{os}-arm"]
    astgen_suffix << "-mac" if OS.mac?
    libexec.glob("frontends/*/bin/astgen/*").each do |f|
      f.unlink unless f.basename.to_s.end_with?(*astgen_suffix)
    end

    # Special case for `SwiftAstGen`
    deuniversalize_machos libexec/"frontends/swiftsrc2cpg/bin/astgen/SwiftAstGen-mac" if OS.mac?

    libexec.children.select { |f| f.file? && f.executable? }.each do |f|
      (bin/f.basename).write_env_script f, Language::Java.overridable_java_home_env("25")
    end
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      void print_number(int x) {
        std::cout << x << std::endl;
      }

      int main(void) {
        print_number(42);
        return 0;
      }
    CPP

    assert_match "Parsing code", shell_output("#{bin}/joern-parse test.cpp")
    assert_path_exists testpath/"cpg.bin"
  end
end
