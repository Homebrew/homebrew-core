class Jabba < Formula
  desc "Cross-platform Java Version Manager"
  # fork blessed by previous maintener https://github.com/shyiko/jabba/issues/833#issuecomment-1338648294
  homepage "https://github.com/Jabba-Team/jabba"
  url "https://github.com/Jabba-Team/jabba/archive/refs/tags/0.15.0.tar.gz"
  sha256 "36607ef03a196719403f138e3d7f5591f6ed253b772e82501849bb95fdb47a2b"
  license "Apache-2.0"
  head "https://github.com/Jabba-Team/jabba.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "0a7237aedc93ca754c76705056b54c4b4bd268fd3ebff2d4ffa4993e01942d76"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f5b5c7a3c918e988ce397a6ca153037693bcd6a08053d9fd3dc200182dd39df9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb7bed11f22a8412103ab90b04570279713cd332f5920335024e49bb27df6ea5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "44c9422415d69c684e608ef079f2955a49bd10df6eba5671b9de35d5b619b8e4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2d5fafaa1ab52ad3f468ea6222a8cc9285119f45f7da71991e7f8e864a17871e"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fae9ed50ba3220880e9eaac0c92d39121cd937237c3f7ca2d5f27a90b5ff67fc"
  end

  depends_on "go" => :build

  # `test do` block downloads and installs a JDK
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["JABBA_GET"] = "false"
    inreplace "Makefile", " bash install.sh", " bash install.sh --skip-rc"
    system "make", "install", "VERSION=#{version}", "JABBA_HOME=#{prefix}"
    generate_completions_from_executable(bin/"jabba", shell_parameter_format: :cobra)
  end

  def caveats
    <<~EOS
      Add the following line to your ~/.bashrc or ~/.zshrc file:
        [ -s "#{opt_prefix}/jabba.sh" ] && . "#{opt_prefix}/jabba.sh"

      If you use the Fish shell then add the following line to your ~/.config/fish/config.fish:
        [ -s "#{opt_prefix}/jabba.fish" ]; and source "#{opt_prefix}/jabba.fish"
    EOS
  end

  test do
    assert_path_exists opt_prefix/"jabba.sh", "Caveat is outdated!"
    assert_path_exists opt_prefix/"jabba.fish", "Caveat is outdated!"

    ENV["JABBA_HOME"] = testpath/"jabba_home"
    jdk_version = "zulu@17"
    system bin/"jabba", "install", jdk_version
    jdk_path = assert_match(/^export JAVA_HOME="([^"]+)"/,
                           shell_output("#{bin}/jabba use #{jdk_version} 3>&1"))[1]
    assert_match 'openjdk version "17',
                 shell_output("#{jdk_path}/bin/java -version 2>&1")
  end
end
