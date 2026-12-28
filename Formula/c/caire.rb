class Caire < Formula
  desc "Content aware image resize tool"
  homepage "https://github.com/esimov/caire"
  url "https://github.com/esimov/caire/archive/refs/tags/v1.6.1.tar.gz"
  sha256 "caad6520cc42a17216d5cd95f18cb778d42844468cfb1405e5bee71d36f023c6"
  license "MIT"
  head "https://github.com/esimov/caire.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "cc6e38d08033d6b93245ac2fc607005491c09d7330971c24b478159fbc6e9b71"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b475bbad8ebe456184c5912c39875b9fc12471f51adf08cc8c2467823836af82"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aa7ce55c29d40c4c9ec8dcf49aedcfa655ecb742388e77c0038a56e9c782b44d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c14bd32cf9d36e43e277618dee38055449c51fc5addc7b7ce292e75d8d0b0907"
    sha256 cellar: :any,                 arm64_linux:       "9d5460c58efc60e8174ef8a74c0da5e3298114402360e0fe8bab07ed41cc2956"
    sha256 cellar: :any,                 x86_64_linux:      "ed712044c5003d2b2bff9ef36480b5d46f687a11035a160c1eafb16ccea88b22"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "vulkan-headers" => :build
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "libxcursor"
    depends_on "libxfixes"
    depends_on "libxkbcommon"
    depends_on "wayland"
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Workaround to avoid patchelf corruption when cgo is required (for gioui.org/internal/vk)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "./cmd/caire"
  end

  test do
    system bin/"caire", "-in", test_fixtures("test.png"), "-out", testpath/"test_out.png",
                        "-width=1", "-height=1", "-perc=1", "-preview=false"
    assert_path_exists testpath/"test_out.png"
    assert_match version.to_s, shell_output("#{bin}/caire -help 2>&1")
  end
end
