class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.719.tar.gz"
  sha256 "22e16d8387aaaba74ec72a93ff6fac836b0258edcc7bbb7b461299073787250f"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "52e30874756058e8d37b46ea51632779e92b6571123357efa547b1ec2ccd53ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "65e45eeca18c4121ad3cbaf93109f33f871f3089e0278dfe88fae66aa52cbe8a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "65e45eeca18c4121ad3cbaf93109f33f871f3089e0278dfe88fae66aa52cbe8a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1d5b33148e5bb3f1e5401b568976215bdece758630857cd2825a198b3002792"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3c2928e6a8429dc45c20f1628a8edc22993403f66897c88b6f4a40a52edac696"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "adfb09117e77026f7b9b5a737d537ca0e1e5435c5f3d6169f83fa6b3fcece14d"
  end

  depends_on "sbt" => :build
  depends_on "astgen"
  depends_on "coreutils"
  depends_on "openjdk@25"
  depends_on "php"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "sbt", "--server", "stage"
  end

  def install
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
