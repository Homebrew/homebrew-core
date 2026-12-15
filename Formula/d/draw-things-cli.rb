class DrawThingsCli < Formula
  desc "Local inference and LoRA training CLI for Draw Things"
  homepage "https://github.com/drawthingsai/draw-things-community"
  url "https://github.com/drawthingsai/draw-things-community/archive/refs/tags/v26.1128.0.tar.gz"
  sha256 "4ba4d0696862c667523c1ab05a29dcaecccc0de1a6270ac38fceb6e3e6ea21ec"
  license "GPL-3.0-or-later"

  bottle do
    manifest_sha256 "9874a7549c23084447c08b3c40132b70b52d02dade63382912517cd39967f8db"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b98f1a11eea46ab920b27e49014d28e7be23566f9c459dd0177598ba2b3b5f3d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "729cd7cf496c7f75e0b6572f280bebd2a05f871ae79ac3478b890631d68586d7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5546ec6dd87930e5bb26f61cf0aa9756fc90d1513d62d66fe5cfe8dec7eee526"
  end

  depends_on xcode: ["26.3", :build]
  depends_on macos: :sequoia # aligned to build Xcode as cannot cross-compile

  uses_from_macos "swift" => :build

  deny_network_access!

  def fetch
    system "swift", "package", "resolve", "--disable-sandbox"
  end

  def install
    system "swift", "build", "--product", "draw-things-cli", *std_swift_args
    bin.install ".build/release/draw-things-cli"

    generate_completions_from_executable(bin/"draw-things-cli", "completion")
  end

  test do
    # Point --models-dir into testpath: the default location is outside the
    # test sandbox and depends on host state (Draw Things app container)
    models_dir = testpath/"Models"

    list = shell_output("#{bin}/draw-things-cli models list --downloaded-only --offline --models-dir #{models_dir}")
    assert_match "No models found.", list

    generate = shell_output(
      "#{bin}/draw-things-cli generate --models-dir #{models_dir} --model test --output . --prompt 'test' 2>&1", 64
    )
    assert_match "Error: Could not resolve --model 'test'.", generate
  end
end
