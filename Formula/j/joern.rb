class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.721.tar.gz"
  sha256 "b58cbd737df290a62e314916cf43e3a6efc0e543fd1a3d70e39e921592de0ed3"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "7d82a0f9e9ac1ab398494df1fd3c6461e527cfbebd9f24c16e5b074c1d481bf1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56418c6d70796ba2667221059b0439f14aff2a5e41a2f1f9453cf0b154803c0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6f1e8a5336dd2b4070b6c6c4a7f36b3fab26ae4cc1ba822ac3158c5e9ffe3e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e40fb5f8c8f9e656511ec776d5e75c14312fa88295abe5cc5f8ccaac4cacf052"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "410edaf6e8a8327ba93658a23bd08a847658a11988dd82b7e162bc8bb1354895"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7eab6d71a91fd880d77669899142c173ac42a0b29300f8114fbd4a1690f6457b"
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
