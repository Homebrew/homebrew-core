class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.713.tar.gz"
  sha256 "42e5641f0ead2d7b916ac3f0716726318ece9f3f9b3fb2ad23cd92d093a0b913"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "f1541add7c895a208b27052155a319ac066468f790425455adaf0b7715befe4a"
    sha256                               arm64_golden_gate: "790bc8cbbdb5e221202845cf9a04a26b92a59aca1dba358d4dd50c32463d4327"
    sha256                               arm64_tahoe:       "790bc8cbbdb5e221202845cf9a04a26b92a59aca1dba358d4dd50c32463d4327"
    sha256                               arm64_sequoia:     "790bc8cbbdb5e221202845cf9a04a26b92a59aca1dba358d4dd50c32463d4327"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f6154c7b4383a34783290a46a83ac13dee90622c1ba58956818e2e89de8ddc9"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "94958b6379bb5c43addaf0f6ae7e6022ee76bd9b452ac25d9e452361e30f497c"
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
