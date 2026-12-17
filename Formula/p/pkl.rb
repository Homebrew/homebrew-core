class Pkl < Formula
  desc "CLI for the Pkl programming language"
  homepage "https://pkl-lang.org"
  url "https://github.com/apple/pkl/archive/refs/tags/0.33.2.tar.gz"
  sha256 "5652c2ce609a1fb2ce3370ebd3efe95fd633685def24bcc1174dba9d550d31ef"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "0544b4cd719f9197411b93d672b14e4d1f39027825d630d02b1f6287e8c7e159"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "09750d4cf6829fe404b62fae2352a4ca582de1441ca9511e4984aaa5260d18d2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a8e638ad13e4e95cff3fbc9682f13e129fcc93d025319bab709936f9fea0805a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d13b1884b43d7b6b330e3689c8481bebe7d8c56655bdc907d0e54d1cd64981d"
    sha256 cellar: :any,                 arm64_linux:       "18fbae1dd50f11f9835eb70a5da1e2ca28dfce026d5e9b7861cfbcd0e7d8b67a"
    sha256 cellar: :any,                 x86_64_linux:      "1f1528311e7b127c730e2627ea40ed9a3c48fe49d1c528a03f7723dce053fc1e"
  end

  depends_on "gradle" => :build
  depends_on "openjdk@21" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = dep("openjdk").opt_prefix

    arch = Hardware::CPU.arm? ? "aarch64" : "amd64"
    target_os = OS.mac? ? "mac" : "linux"
    job_name = "pkl-cli:#{target_os}Executable#{arch.capitalize}"

    args = %W[
      --no-daemon
      -DreleaseBuild=true
      -Dpkl.native-Dpolyglot.engine.userResourceCache=#{HOMEBREW_CACHE}/polyglot-cache
    ]

    system "gradle", *args, job_name
    archive_os = OS.mac? ? "macos" : "linux"
    bin.install "pkl-cli/build/executable/pkl-#{archive_os}-#{arch}" => "pkl"
    generate_completions_from_executable(bin/"pkl", "shell-completion")
  end

  test do
    assert_equal "1", pipe_output("#{bin}/pkl eval -x bar -", "bar = 1")

    assert_match version.to_s, shell_output("#{bin}/pkl --version")
  end
end
