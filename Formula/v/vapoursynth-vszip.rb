class VapoursynthVszip < Formula
  desc "VapourSynth Zig Image Process"
  homepage "https://github.com/dnjulek/vapoursynth-zip"
  url "https://files.pythonhosted.org/packages/93/6d/300c235696442d78bf7a646b265992474f09c7011fbd151fb00902c348e5/vapoursynth_vszip-25.0.0.tar.gz"
  sha256 "3137f34211adcce91845a92d54f84249adad2e668e9366d9fb382b267242114a"
  license "MIT"
  compatibility_version 1

  bottle do
    manifest_sha256 "6b0f8a2185d12f40f4c9ec50bee65e5e50ca23100353cd106a42c396e1ccf06a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "149c9ecbc561baca61bda410dcbd6bcf0c09dfc71577992338aa1e97251dca62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bfa7dc52b8b234552c5b84c8ad623e48c309b29dfd37e6dffe00e1b35b4416b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "766abdd446747673f8eac303e7a711030312f1d045d96939944f81399122d216"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0b66b95547336ca1aaad3e9991295f59c62adddb7e190fae57467905e0d0157"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0f7952186ed2e1e5efdd2080cf159c354ea3269c5adf73adcc73d092d1ffa260"
  end

  depends_on "zig" => :build
  depends_on "python@3.15"
  depends_on "vapoursynth"

  preserve_rpath # skip unnecessary relocation for plugin which avoids headerpad errors

  pypi_packages exclude_packages: "vapoursynth"

  deny_network_access!

  def fetch
    system "zig", "build", "--fetch=all"
  end

  def install
    plugindir = "#{Language::Python.site_packages(python3)}/vapoursynth/plugins"
    system "zig", "build", "--prefix-lib-dir", plugindir, *std_zig_args
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      from vapoursynth import core
      print(core.vszip.ImageRead("#{test_fixtures("test.png")}"))
    PYTHON
    assert_match "Width: 8", shell_output("#{python3} test.py")
  end
end
