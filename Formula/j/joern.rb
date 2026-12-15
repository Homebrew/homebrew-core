class Joern < Formula
  desc "Open-source code analysis platform based on code property graphs"
  homepage "https://joern.io/"
  url "https://github.com/joernio/joern/archive/refs/tags/v4.0.711.tar.gz"
  sha256 "a11970e2c4074e2c57aee8cde346173bb9a9a0d652f458e430188acd1ef876e0"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    throttle days: 1
  end

  bottle do
    manifest_sha256 "225ac2722c891f1b140e02017e41d2d173ab56964fb584affad0b5cd90f1206a"
    sha256                               arm64_golden_gate: "559b2a51185df5670d3fb85401fcf9d7b078209c8ca13c9b49afaddfe1d616b4"
    sha256                               arm64_tahoe:       "5f41f8ade32bd26e077d84f873cbb49cac88cef3906226793d831a328cd7ee04"
    sha256                               arm64_sequoia:     "8f1ba073d8e5124e30b8d99578a36ebe5adcfc926bf420ec1f4e96e8606c8aa1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9807f047962bc76eb9a999f60cb77bed416844d9d84924d67f575e9ab032d186"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bfc3648d141c365763627bbf1ec398bc4c9aa90022e50ac846c7ab1433dd2fc4"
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
