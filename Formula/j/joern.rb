class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.720.tar.gz"
  sha256 "63a58e7c779ebc2ea8daf4e6d4feda6f0d1e1937b37895076acbe3942a0fe520"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "58505912803de746e227b19a6450c1d711ec7f567004a8b6bae8846b369629e2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1d3c7f8fd9a45aebd5868cc8dcf9e1f8634f40e6de710c8f5d1b771ad78854aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "036177f52d30e28ae98c63acb4ae1d0e9e70fe9e94fd19d88d0855930a0d8d7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d3c7f8fd9a45aebd5868cc8dcf9e1f8634f40e6de710c8f5d1b771ad78854aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c129ca28d587f2ebc470a3c6727c25b7faf8464421db8c8b7e9ba2aca555168f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d8eecd03bd43926d34f0c627ff88a74bb1850c435c0524ceacc33cf3dc0f24c4"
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
