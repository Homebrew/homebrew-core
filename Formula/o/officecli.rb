class Officecli < Formula
  desc "Read, edit, and automate Office documents (.docx, .xlsx, .pptx)"
  homepage "https://github.com/iOfficeAI/OfficeCLI"
  url "https://github.com/iOfficeAI/OfficeCLI/archive/refs/tags/v1.0.166.tar.gz"
  sha256 "7170a036d7c27f78181968c3ed54d7b4368723885ca4cae4d18f0d57e70d8505"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "24efad0db7df4ec13485a15bda85914034ee12630d30b4b6bcd3aec62b198b8c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "73fd08e65ffd55f8501855e53f7059c87ca437d429e22a78b1d143df8221f6af"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "230397f8ea189a0813af967504ef61978892ce72d4a60053fe58a3585c25a83c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "271dc30f8e2b3803139c796c8b420128f9c74bf30b29ee2360435a2be97b56a9"
    sha256 cellar: :any,                 arm64_linux:       "2c545293a315772a99f45ac6af7e5eab284923621377727f3a4502d4e05c35f1"
    sha256 cellar: :any,                 x86_64_linux:      "9e89e748700446e3d45c24209e8ce697980d11ff47bc8721306d76ad244b87bd"
  end

  depends_on "dotnet@10"

  deny_network_access!

  def fetch
    system "dotnet", "restore", "src/officecli/officecli.csproj", "--use-current-runtime"
  end

  def install
    # .NET named mutexes need `XDG_RUNTIME_DIR` (or `USER`) on Linux, which build containers may lack
    ENV["XDG_RUNTIME_DIR"] = buildpath

    dotnet = Formula["dotnet@10"]
    args = %W[
      --configuration Release
      --framework net#{dotnet.version.major_minor}
      --output #{libexec}
      --no-restore
      --no-self-contained
      --use-current-runtime
      -p:PublishTrimmed=false
      -p:AppHostRelativeDotNet=#{dotnet.opt_libexec.relative_path_from(libexec)}
      -p:Version=#{version}
    ]
    system "dotnet", "publish", "src/officecli/officecli.csproj", *args
    bin.install_symlink libexec/"officecli"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/officecli --version")
    system bin/"officecli", "create", "test.docx"
    assert_path_exists testpath/"test.docx"
    system bin/"officecli", "add", "test.docx", "/body", "--type", "paragraph", "--prop", "text=Hello from Homebrew"
    output = shell_output("#{bin}/officecli view test.docx text --json")
    assert_match "Hello from Homebrew", output
  end
end
