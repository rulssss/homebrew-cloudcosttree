class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.42/cloudcosttree-darwin-arm64"
      sha256 "45f77527ac55ee9740072ab39be5f9e5876afe1225ac3d805028c0e780dd2a14"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.42/cloudcosttree-darwin-amd64"
      sha256 "2dc5116a241891a89eca38058cb24ec006f83dc4623bd9b9f03dd2b524df9396"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.42/cloudcosttree-linux-arm64"
      sha256 "3e67a4dc4ab450fef68224929081b0bd5f94d7521215355099e2a3a19289283a"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.42/cloudcosttree-linux-amd64"
      sha256 "8a7b69f84f837322ea2836a7c7dff90ff02343517fab5ee17edbfcd035a042b2"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.42/prices.json"
    sha256 "47a6729912db17fd0d4129fcb98023379244b33597ac957b3244b03bd11fb51e"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
