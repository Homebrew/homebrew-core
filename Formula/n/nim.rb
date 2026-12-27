class Nim < Formula
  desc "Statically typed compiled systems programming language"
  homepage "https://nim-lang.org/"
  license "MIT"
  compatibility_version 2
  head "https://github.com/nim-lang/Nim.git", branch: "devel"

  stable do
    url "https://nim-lang.org/download/nim-2.4.4.tar.xz"
    sha256 "cbca6a1e440c2b76bd79ba0de4930c7095431609f916c99835a96eb9d67418f0"

    resource "atlas" do
      url "https://github.com/nim-lang/atlas/archive/refs/tags/0.16.4.tar.gz"
      sha256 "0f7d662a6c14b0be765fe9fbd1238fb1373e4a301b98ac55a3b05d75f08358fd"

      livecheck do
        url "https://raw.githubusercontent.com/nim-lang/Nim/refs/tags/v#{LATEST_VERSION}/koch.nim"
        regex(/AtlasStableCommit = "\h+"\s*# v?(\d+(?:\.\d+)+)/i)
      end
    end
  end

  livecheck do
    url "https://nim-lang.org/install.html"
    regex(/href=.*?nim[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5d2d3445d49876540e310b3de9be6cf40b0a345f245478fbbeb4b3d3e65ac296"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "29c1ff877f4a6fbe5ede188cfdbf16151b71939d9645356d74c85321ff39b3d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b6f4ea776226dc0573716f36179bc89d5f0660d1918c282cb4a6d4ca156e5ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9b3851646ac3f51516bcd8f22f3d0be22e74a68382e00d605172c2c00a89ce8a"
    sha256 cellar: :any,                 arm64_linux:       "e94c9dcb2a5feb159cc903d2d1e594a64a920e5bc96d9e21521b7b1970887957"
    sha256 cellar: :any,                 x86_64_linux:      "faffe7b2d34efbbcbf1f640c77691782de8ff1c8807479fbd0991422a3708bed"
  end

  depends_on "help2man" => :build

  on_linux do
    depends_on "openssl@4"
  end

  conflicts_with "atlas", "mongodb-atlas-cli", because: "both install `atlas` executable"

  deny_network_access!

  def fetch
    return unless build.head?

    # this will clone https://github.com/nim-lang/csources_v1
    # at some hardcoded revision
    system "/bin/sh", "build_all.sh"
  end

  def install
    if build.head?
      # Build a new version of the compiler with readline bindings
      system "./koch", "boot", "-d:release", "-d:nimUseLinenoise"
    else
      # Manually prepare Atlas source so `koch tools` doesn't require network access
      resource("atlas").stage("dist/atlas")
      (buildpath/"dist/atlas/dist").install_symlink buildpath/"dist/nimble/vendor/sat"

      system "/bin/sh", "build.sh"
      system "bin/nim", "c", "-d:release", "koch"
      system "./koch", "boot", "-d:release", "-d:nimUseLinenoise"
      system "./koch", "tools"
    end

    system "./koch", "geninstall"
    system "/bin/sh", "install.sh", prefix

    system "help2man", "bin/nim", "-o", "nim.1", "-N"
    man1.install Utils::Gzip.compress("nim.1")

    # Bash completions aren't compatible with old macOS bash
    bash_completion_v2 = share/"bash-completion/completions"
    bash_completion_v2.install "tools/nim.bash-completion" => "nim"
    bash_completion_v2.install "dist/nimble/nimble.bash-completion" => "nimble"
    zsh_completion.install "tools/nim.zsh-completion" => "_nim"
    zsh_completion.install "dist/nimble/nimble.zsh-completion" => "_nimble"

    target = prefix/"nim/bin"
    bin.install_symlink target/"nim"
    tools = %w[nimble nimpretty nimsuggest atlas testament]
    tools << "nimgrep" if OS.mac? # needs pcre; can use system library on macOS
    tools.each do |t|
      args = %w[--no-discard-stderr] if t == "testament"
      system "help2man", buildpath/"bin"/t, "-o", "#{t}.1", "-N", *args

      man1.install Utils::Gzip.compress("#{t}.1")
      target.install buildpath/"bin"/t
      bin.install_symlink target/t
      bash_completion_v2.install "tools/#{t}.bash-completion" => t if File.exist?("tools/#{t}.bash-completion")
    end
  end

  test do
    (testpath/"hello.nim").write <<~NIM
      echo("hello")
    NIM
    assert_equal "hello", shell_output("#{bin}/nim compile --verbosity:0 --run #{testpath}/hello.nim").chomp

    (testpath/"hello.nimble").write <<~NIM
      version = "0.1.0"
      author = "Author Name"
      description = "A test nimble package"
      license = "MIT"
      requires "nim >= 0.15.0"
    NIM
    assert_equal "name: \"hello\"\n", shell_output("#{bin}/nimble dump").lines.first
  end
end
