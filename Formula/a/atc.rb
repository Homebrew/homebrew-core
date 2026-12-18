class Atc < Formula
  desc "Coding agent with statically tracked Scala 3 capabilities"
  homepage "https://lampepfl.github.io/atc/"
  url "https://github.com/lampepfl/atc/archive/refs/tags/0.3.0.tar.gz"
  sha256 "8b36deb4a1ba4c8ced2e533e795d72c523f0078a7a21acde16a95d472ea8970f"
  license "Apache-2.0"
  head "https://github.com/lampepfl/atc.git", branch: "main"

  depends_on "mill" => :build
  depends_on "openjdk"

  deny_network_access!

  def fetch
    ENV["JAVA_HOME"] = Language::Java.java_home
    ENV["COURSIER_CACHE"] = buildpath/".coursier"
    system "mill", "--no-daemon", "__.prepareOffline"
  end

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home
    ENV["COURSIER_CACHE"] = buildpath/".coursier"

    system "mill", "--no-daemon", "--offline", "dist"

    # distro.txt marks the install as package-managed,
    # which disables the wrapper's self-update,
    # setup/uninstall commands and its writes to the cache directory.
    jars = libexec/"jars"
    jars.install "out/dist.dest/atc.jar", "out/dist.dest/atc-lib.jar"
    (jars/"release.txt").write "homebrew|v#{version}\n"
    (jars/"distro.txt").write "Homebrew\n"

    libexec.install "atc"
    (bin/"atc").write_env_script libexec/"atc",
      PATH:          "#{formula_opt_bin("openjdk")}:$PATH",
      ATC_CACHE_DIR: jars
  end

  test do
    assert_match "atc #{version}", shell_output("#{bin}/atc --version")

    (testpath/"config.json").write <<~JSON
      {"providers": {"echo": {"api": "echo", "models": {"echo": {}}}}, "model": "echo"}
    JSON
    output = pipe_output("#{bin}/atc -c #{testpath}/config.json -C #{testpath} -p 'run: 6 * 7'", "", 0)
    assert_match "42", output
  end
end
