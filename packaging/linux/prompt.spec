Name: prompt-terminal
Version: %{prompt_version}
Release: 1%{?dist}
Summary: Warp-inspired native terminal built with Blood
License: MIT
URL: https://github.com/rupeshkafle/prompt-terminal
VCS: git:https://github.com/rupeshkafle/prompt-terminal.git
BuildArch: x86_64

%description
Prompt is a native Linux terminal prototype written in Blood. It provides a PTY
terminal with tabs, split panes, command palette, settings, themes, shell
integration, desktop notifications, and workflow manifests.

%prep
# Packaging consumes an already-built, staged tree from scripts/package-linux.sh.

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_bindir} %{buildroot}%{_libdir}/prompt %{buildroot}%{_datadir}/applications %{buildroot}%{_datadir}/icons %{buildroot}%{_datadir}/metainfo %{buildroot}%{_docdir}/prompt-terminal
cp -a %{prompt_stage}/usr/bin/prompt %{buildroot}%{_bindir}/prompt
cp -a %{prompt_stage}/usr/lib/prompt/libwgpu_native.so %{buildroot}%{_libdir}/prompt/libwgpu_native.so
cp -a %{prompt_stage}/usr/share/applications/com.rupeshkafle.Prompt.desktop %{buildroot}%{_datadir}/applications/com.rupeshkafle.Prompt.desktop
cp -a %{prompt_stage}/usr/share/metainfo/com.rupeshkafle.Prompt.appdata.xml %{buildroot}%{_datadir}/metainfo/com.rupeshkafle.Prompt.appdata.xml
cp -a %{prompt_stage}/usr/share/icons/hicolor %{buildroot}%{_datadir}/icons/hicolor
cp -a %{prompt_stage}/usr/share/doc/prompt-terminal/. %{buildroot}%{_docdir}/prompt-terminal/

%post
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database %{_datadir}/applications || :
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  for size in %{_datadir}/icons/hicolor/*; do
    if [ -d "$size" ]; then
      gtk-update-icon-cache -f -t "$size" >/dev/null 2>&1 || :
    fi
  done
fi

%postun
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database %{_datadir}/applications || :
fi

%files
%defattr(-,root,root,-)
%{_bindir}/prompt
%{_libdir}/prompt/libwgpu_native.so
%{_datadir}/applications/com.rupeshkafle.Prompt.desktop
%{_datadir}/metainfo/com.rupeshkafle.Prompt.appdata.xml
%{_datadir}/icons/hicolor
%license %{_docdir}/prompt-terminal/copyright
%doc %{_docdir}/prompt-terminal/BLOOD-MIT.txt
%doc %{_docdir}/prompt-terminal/README.md

%changelog
* Fri Jan 01 2027 Rupesh Kafle <rupeshkafle@gmail.com> - 0.1.0-1
- First packaged Linux release.
