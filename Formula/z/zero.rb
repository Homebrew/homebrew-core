class Zero < Formula
  desc "Terminal coding agent you own"
  homepage "https://zero.twigpine.com/"
  url "https://github.com/Twigpine/zero/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "4aeabad163ef708f2adca0e14615ed4d3cb5d25e123da94372d7d62b668ef6c8"
  license "MIT"
  head "https://github.com/Twigpine/zero.git", branch: "main"

  bottle do
    manifest_sha256 "21e024b06f62fe30e1ee9dc7c4c7b7696d7bf8a3137ebd75d2e311be0fabe624"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f11ea42e0737f98dce7511d937911bb71db099a3c241778ef7613de9c8f68c34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f11ea42e0737f98dce7511d937911bb71db099a3c241778ef7613de9c8f68c34"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f11ea42e0737f98dce7511d937911bb71db099a3c241778ef7613de9c8f68c34"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8cb238223f16bb1516ddfed59d28650cd6d74713cba1419a8b63af9ee311410a"
    sha256 cellar: :any,                 x86_64_linux:      "0129b6bc3dc610f7f26e4ae50e96239ebf989fe76f2489bba7e1122476a1f6b8"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/Twigpine/zero/internal/cli.version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/zero"
  end

  test do
    (testpath/"cmd").mkpath
    (testpath/"cmd/main.go").write <<~GO
      package main

      func main() {}
    GO

    assert_match version.to_s, shell_output("#{bin}/zero --version")

    output = shell_output("#{bin}/zero repo-map --max-files 3 --max-depth 2")
    assert_match "Repo map", output
    assert_match "cmd/main.go", output
  end
end
