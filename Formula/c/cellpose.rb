class Cellpose < Formula
  include Language::Python::Virtualenv

  desc "Generalist algorithm for cell and nucleus segmentation"
  homepage "https://www.cellpose.org/"
  url "https://files.pythonhosted.org/packages/89/e8/ebd998a465bdf8f3281426698812e1ecc0ee158f4fd82ec9faf236949768/cellpose-4.3.tar.gz"
  sha256 "90cb516de32657906e5be9642369d51c37f21059989b14acfe7916e28e793153"
  license "BSD-3-Clause"
  head "https://github.com/MouseLand/cellpose.git", branch: "main"

  bottle do
    manifest_sha256 "e2de80822ba990d91e4dd242c825e4d40546b22edf2ac738005623fc54b3eb05"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6058bf4039dc10ce1749220a5ce462b2279c252dc9a58b17f6b3adbb31ad9dba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d393214823a45ec95b18b53a450c6e0edfb304c1454106669dc969d58bb9ada"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c1d4c0359b9447a398e02d9888929d6db5c3c67077ba78a98c101703ec71b8fe"
    sha256 cellar: :any,                 arm64_linux:       "7125a78f08a587a24d0af56c6502d8cb37c7c60561b5714e3d9aaa1cd16d20c4"
    sha256 cellar: :any,                 x86_64_linux:      "665a951adf55ad88a791cc6f4b4bb2f21ea031970298587788b7f57acd6d255e"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "python-setuptools" => :build
  depends_on "numpy"
  depends_on "opencv"
  depends_on "python@3.15"
  depends_on "pytorch"
  depends_on "scipy"
  depends_on "torchvision"

  # imagecodecs is only needed by tifffile for optional compressed image formats.
  pypi_packages exclude_packages: %w[imagecodecs meson numpy opencv-python-headless scipy torch torchvision],
                extra_packages:   %w[cython meson-python pbr]

  resource "cython" do
    url "https://files.pythonhosted.org/packages/98/de/dff7f5fcfd06a947b16bbd66568e3e8f291cd9a17c35fd04b43b5a7ad3bf/cython-3.3.2.tar.gz"
    sha256 "e789d9fd939b74fb8c572fc2b689e3b14bd141ba95243693a546064c8179a1d3"
  end

  resource "fastremap" do
    url "https://files.pythonhosted.org/packages/5e/85/dbfb380483c978b437e42c4cb724133e6de05b74941a2fae778e73e4f1a4/fastremap-1.22.0.tar.gz"
    sha256 "1f6f7f78a0363352aedb8fdab34a50fc67c27fb265e5b83912e7aa9aebcfd776"
  end

  resource "fill-voids" do
    url "https://files.pythonhosted.org/packages/f0/ca/b7be6906b27c5620df0ecff8ddbd00b81aa238ca24ec1f9e424cd3f3ff02/fill_voids-2.1.2.tar.gz"
    sha256 "2b9ef2753ffd2394a1948f9a11431a7ff084d4d7024509e0466b1b260be089df"
  end

  resource "meson-python" do
    url "https://files.pythonhosted.org/packages/b4/40/343ae23722d5d66a7b94b752d1b194202640995296379333b274b1860871/meson_python-0.22.1.tar.gz"
    sha256 "52c88628b0e5671592dc2306613fb5f6f3615fd24def059b9894f143b7f9a139"
  end

  resource "natsort" do
    url "https://files.pythonhosted.org/packages/e2/a9/a0c57aee75f77794adaf35322f8b6404cbd0f89ad45c87197a937764b7d0/natsort-8.4.0.tar.gz"
    sha256 "45312c4a0e5507593da193dedd04abb1469253b601ecaf63445ad80f0a1ea581"
  end

  resource "packaging" do
    url "https://files.pythonhosted.org/packages/c3/75/ffb1dc0ed12352139fb4ca0e3fde4325a23e3d0f3f40efe89717bc4f557b/packaging-26.4.tar.gz"
    sha256 "c4b671c41ddb9bf26e543c37723610d28fb6bf7affc4da17cf048d419d2c062a"
  end

  resource "pbr" do
    url "https://files.pythonhosted.org/packages/6b/8d/ce438c28c7958e33184e8ac851ea2225b47a41e5e9e708fa3bddba631135/pbr-7.1.3.tar.gz"
    sha256 "9a4a85b84e906337708009af0b5f5cdabeeb72d4dc213c9e97974da54fd9acc5"
  end

  resource "pyproject-metadata" do
    url "https://files.pythonhosted.org/packages/4f/76/1cae539918a7b1746d624c2f01560b793c22cd8c081157505bb9bbf0e34d/pyproject_metadata-0.12.1.tar.gz"
    sha256 "8809a4df6fe08279b39a8890669506ed3158e0617855ac9aff098fcbe772ae4c"
  end

  resource "roifile" do
    url "https://files.pythonhosted.org/packages/76/7f/0a1d0768be7a686a7e83648b2bf36d91d33d7910965d3680eaddfc76678b/roifile-2026.11.6.tar.gz"
    sha256 "ec82880c154ba1548c83b5bbc52db63ca94fcf73d4b601e5aea2e0ec5f1b3208"
  end

  resource "segment-anything" do
    url "https://files.pythonhosted.org/packages/4f/88/7725f418f2bb4a7ac2e5e8295fbbca2900c70c8fe5ba48b3aff5788af9a2/segment_anything-1.0.tar.gz"
    sha256 "ed0c9f6fb07bbef9c6238a7028a13c8272f1ba6b6305ca73e3e064266503736b"
  end

  resource "tifffile" do
    url "https://files.pythonhosted.org/packages/e1/35/16a25011299b138daee1d38c244cdd95ed1e3f3542c8e1deaab3de0144d7/tifffile-2026.12.12.tar.gz"
    sha256 "6a1aa48dafab2a1308d81a7ae87b4a8ba5a72fea38aa49dfdc7c92a3a6e7c85d"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  allow_network_access! :build

  def install
    # Build without isolation to avoid building another `numpy` and `patchelf`
    no_isolation = %w[meson-python fastremap fill-voids]
    ENV["NO_CYTHON_COMPILE"] = "true"
    venv = virtualenv_create(libexec, python3)
    venv.pip_install resources.reject { |r| no_isolation.include?(r.name) }
    ENV.prepend_path "PATH", libexec/"bin" # `fastremap` runs `cython`
    no_isolation.each { |r| venv.pip_install resource(r), build_isolation: false }
    venv.pip_install_and_link buildpath

    # Load torchvision's virtualenv and its pytorch .pth file.
    # NOTE: This is an exception to our usual policy as building `pytorch` is complicated
    site_packages = Language::Python.site_packages(venv.root/"bin/python3")
    pth_contents = "import site; site.addsitedir('#{formula_opt_libexec("torchvision")}/#{site_packages}')\n"
    (venv.site_packages/"homebrew-torchvision.pth").write pth_contents
  end

  test do
    assert_match "--pretrained_model", shell_output("#{bin}/cellpose --help")

    (testpath/"test.py").write <<~PYTHON
      import numpy as np
      from cellpose import dynamics, metrics

      masks = np.zeros((64, 64), dtype=np.uint16)
      masks[8:24, 8:24] = 1
      masks[36:56, 30:50] = 2

      # Round trip masks -> flows -> masks without pretrained weights;
      # networks are trained on flows scaled by 5
      flows, _ = dynamics.masks_to_flows_gpu(masks)
      cellprob = np.where(masks > 0, 5.0, -5.0)
      result = dynamics.compute_masks(5 * flows, cellprob)

      ap = metrics.average_precision(masks, result)[0]
      assert np.allclose(ap, 1.0), ap
      print(len(np.unique(result)) - 1)
    PYTHON
    assert_equal "2", shell_output("#{libexec}/bin/python test.py").strip
  end
end
