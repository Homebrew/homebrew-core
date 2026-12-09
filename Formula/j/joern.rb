class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.705.tar.gz"
  sha256 "d5f1689a68a9c37c7c7d61ad0b17740495624ef8c175b39370b9e0f25b76783e"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "ef33f6aa2e5398a5fbab076d1b6319a6f50d543e1968d25344edaf61abbf6e45"
    sha256                               arm64_golden_gate: "cde03ab84d26d714c1fec82eb039006b676b66ca5486879a9b7aa93fa74cde96"
    sha256                               arm64_tahoe:       "68adb626a288919a62848b5f16c0759fbf1bd4618a46bb007fdcbe4edb1b604a"
    sha256                               arm64_sequoia:     "3a6e50a0b941252bd76ce67ab3f933b57e5699e1b5855c2e45df49448a8ab734"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4270b43352fc1a506ab0f6403406afdf236434ced632721ead38f89f03a93dd4"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a8e1f171414f434d8629f8b2a996164428d62a01022add3a1296d4af9adad0fd"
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
