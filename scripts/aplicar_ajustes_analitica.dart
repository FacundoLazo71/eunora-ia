// Ejecuta desde la raíz del repositorio: dart run scripts/aplicar_ajustes_analitica.dart
// Aplica cambios verificados a 03.1/03.3 y actualiza pruebas antiguas.
// Los tres archivos se validan antes de escribir ninguno.
import 'dart:convert';
import 'dart:io';

class _Patch {
  const _Patch(this.name, this.before64, this.after64, this.label);
  final String name;
  final String before64;
  final String after64;
  final String label;
}

void main() {
  final paths = <String, String>{
    'analytics': 'lib/features/analytics/analytics_page.dart',
    'wellbeing': 'lib/features/analytics/analytics_wellbeing_page.dart',
    'wellbeing_tests':
        'test/features/analytics/analytics_wellbeing_page_test.dart',
  };
  final original = <String, String>{};
  final updated = <String, String>{};
  for (final e in paths.entries) {
    final file = File(e.value);
    if (!file.existsSync()) {
      stderr.writeln('Falta ${e.value}. Ejecuta desde la raíz de Eunora.');
      exit(1);
    }
    original[e.key] = file.readAsStringSync();
    // Evita fallos por finales de línea de Windows.
    updated[e.key] = original[e.key]!.replaceAll('\r\n', '\n');
  }

  stdout.writeln('Parche de Analítica v2: coincidencias flexibles');
  const patches = <_Patch>[
    _Patch(
      'analytics',
      'aW1wb3J0ICdkb21haW4vd2VsbGJlaW5nX2RhdGEuZGFydCc7',
      'aW1wb3J0ICdkb21haW4vd2VsbGJlaW5nX2RhdGEuZGFydCc7CmltcG9ydCAnLi4vaG9tZS9kYXRhL21vb2RfZW5lcmd5X3N0b3JlLmRhcnQnOw==',
      'analytics import store',
    ),
    _Patch(
      'analytics',
      'ICAgIHRoaXMubWVzc2FnZXNJbnRlcnZlbnRpb25zUmVwb3NpdG9yeSwKICB9KTs=',
      'ICAgIHRoaXMubWVzc2FnZXNJbnRlcnZlbnRpb25zUmVwb3NpdG9yeSwKICAgIHRoaXMud2VsbGJlaW5nUmVwb3NpdG9yeSwKICAgIHRoaXMubW9vZEVuZXJneVN0b3JlLAogIH0pOw==',
      'analytics constructor shared data',
    ),
    _Patch(
      'analytics',
      'ICBmaW5hbCBNZXNzYWdlc0ludGVydmVudGlvbnNSZXBvc2l0b3J5PyBtZXNzYWdlc0ludGVydmVudGlvbnNSZXBvc2l0b3J5Ow==',
      'ICBmaW5hbCBNZXNzYWdlc0ludGVydmVudGlvbnNSZXBvc2l0b3J5PyBtZXNzYWdlc0ludGVydmVudGlvbnNSZXBvc2l0b3J5OwogIGZpbmFsIFdlbGxiZWluZ1JlcG9zaXRvcnk/IHdlbGxiZWluZ1JlcG9zaXRvcnk7CiAgZmluYWwgTW9vZEVuZXJneVN0b3JlPyBtb29kRW5lcmd5U3RvcmU7',
      'analytics shared fields',
    ),
    _Patch(
      'analytics',
      'ICBXZWxsYmVpbmdSZXBvc2l0b3J5IGdldCBfd2VsbGJlaW5nUmVwb3NpdG9yeSA9PiAoX3N1bW1hcnk/LmlzRGVtbyA/PyBmYWxzZSkKICAgICAgPyBEZW1vV2VsbGJlaW5nUmVwb3NpdG9yeSgpCiAgICAgIDogRW1wdHlXZWxsYmVpbmdSZXBvc2l0b3J5KCk7',
      'ICBXZWxsYmVpbmdSZXBvc2l0b3J5IGdldCBfd2VsbGJlaW5nUmVwb3NpdG9yeSA9PgogICAgICB3aWRnZXQud2VsbGJlaW5nUmVwb3NpdG9yeSA/PwogICAgICAoKF9zdW1tYXJ5Py5pc0RlbW8gPz8gZmFsc2UpCiAgICAgICAgICA/IERlbW9XZWxsYmVpbmdSZXBvc2l0b3J5KCkKICAgICAgICAgIDogRW1wdHlXZWxsYmVpbmdSZXBvc2l0b3J5KCkpOw==',
      'analytics use shared repository',
    ),
    _Patch(
      'analytics',
      'ICAgICAgICBidWlsZGVyOiAoXykgPT4gRXVub3JhQW5hbHl0aWNzV2VsbGJlaW5nUGFnZSgKICAgICAgICAgIHJlcG9zaXRvcnk6IF93ZWxsYmVpbmdSZXBvc2l0b3J5LA==',
      'ICAgICAgICBidWlsZGVyOiAoXykgPT4gRXVub3JhQW5hbHl0aWNzV2VsbGJlaW5nUGFnZSgKICAgICAgICAgIHJlcG9zaXRvcnk6IF93ZWxsYmVpbmdSZXBvc2l0b3J5LAogICAgICAgICAgbW9vZEVuZXJneVN0b3JlOiB3aWRnZXQubW9vZEVuZXJneVN0b3JlLA==',
      'analytics forward store to wellbeing',
    ),
    _Patch(
      'wellbeing',
      'aW1wb3J0ICdkb21haW4vd2VsbGJlaW5nX2RhdGEuZGFydCc7',
      'aW1wb3J0ICdkb21haW4vd2VsbGJlaW5nX2RhdGEuZGFydCc7CmltcG9ydCAnLi4vaG9tZS9kYXRhL21vb2RfZW5lcmd5X3N0b3JlLmRhcnQnOw==',
      'wellbeing import user records',
    ),
    _Patch(
      'wellbeing',
      'ICAgIHRoaXMub25TZWxlY3RTZWN0aW9uLAogIH0pOw==',
      'ICAgIHRoaXMub25TZWxlY3RTZWN0aW9uLAogICAgdGhpcy5tb29kRW5lcmd5U3RvcmUsCiAgfSk7',
      'wellbeing constructor',
    ),
    _Patch(
      'wellbeing',
      'ICBmaW5hbCBWYWx1ZUNoYW5nZWQ8U3RyaW5nPj8gb25TZWxlY3RTZWN0aW9uOw==',
      'ICBmaW5hbCBWYWx1ZUNoYW5nZWQ8U3RyaW5nPj8gb25TZWxlY3RTZWN0aW9uOwogIGZpbmFsIE1vb2RFbmVyZ3lTdG9yZT8gbW9vZEVuZXJneVN0b3JlOw==',
      'wellbeing store field',
    ),
    _Patch(
      'wellbeing',
      'ICBib29sIF9mYWlsZWQgPSBmYWxzZTsKICBXZWxsYmVpbmdQZXJpb2QgX3BlcmlvZCA9IFdlbGxiZWluZ1BlcmlvZC53ZWVrOw==',
      'ICBib29sIF9mYWlsZWQgPSBmYWxzZTsKICBpbnQgX3JlcXVlc3QgPSAwOwogIFdlbGxiZWluZ1BlcmlvZCBfcGVyaW9kID0gV2VsbGJlaW5nUGVyaW9kLndlZWs7',
      'wellbeing load generation',
    ),
    _Patch(
      'wellbeing',
      'ICB2b2lkIGluaXRTdGF0ZSgpIHsKICAgIHN1cGVyLmluaXRTdGF0ZSgpOwogICAgX2xvYWQoKTsKICB9',
      'ICB2b2lkIGluaXRTdGF0ZSgpIHsKICAgIHN1cGVyLmluaXRTdGF0ZSgpOwogICAgd2lkZ2V0Lm1vb2RFbmVyZ3lTdG9yZT8uYWRkTGlzdGVuZXIoX29uTW9vZEVuZXJneUNoYW5nZWQpOwogICAgX2xvYWQoKTsKICB9CgogIEBvdmVycmlkZQogIHZvaWQgZGlzcG9zZSgpIHsKICAgIHdpZGdldC5tb29kRW5lcmd5U3RvcmU/LnJlbW92ZUxpc3RlbmVyKF9vbk1vb2RFbmVyZ3lDaGFuZ2VkKTsKICAgIHN1cGVyLmRpc3Bvc2UoKTsKICB9CgogIHZvaWQgX29uTW9vZEVuZXJneUNoYW5nZWQoKSB7CiAgICBpZiAobW91bnRlZCkgX2xvYWQoKTsKICB9',
      'wellbeing subscribe store',
    ),
    _Patch(
      'wellbeing',
      'ICBGdXR1cmU8dm9pZD4gX2xvYWQoKSBhc3luYyB7CiAgICBzZXRTdGF0ZSgoKSB7',
      'ICBGdXR1cmU8dm9pZD4gX2xvYWQoKSBhc3luYyB7CiAgICBmaW5hbCByZXF1ZXN0ID0gKytfcmVxdWVzdDsKICAgIHNldFN0YXRlKCgpIHs=',
      'wellbeing track load request',
    ),
    _Patch(
      'wellbeing',
      'ICAgICAgaWYgKCFtb3VudGVkKSByZXR1cm47CiAgICAgIHNldFN0YXRlKCgpIHsKICAgICAgICBfYWxsID0gcmVjb3Jkczs=',
      'ICAgICAgaWYgKCFtb3VudGVkIHx8IHJlcXVlc3QgIT0gX3JlcXVlc3QpIHJldHVybjsKICAgICAgc2V0U3RhdGUoKCkgewogICAgICAgIF9hbGwgPSByZWNvcmRzOw==',
      'wellbeing stale read guard',
    ),
    _Patch(
      'wellbeing',
      'ICAgICAgaWYgKCFtb3VudGVkKSByZXR1cm47CiAgICAgIHNldFN0YXRlKCgpIHsKICAgICAgICBfZmFpbGVkID0gdHJ1ZTs=',
      'ICAgICAgaWYgKCFtb3VudGVkIHx8IHJlcXVlc3QgIT0gX3JlcXVlc3QpIHJldHVybjsKICAgICAgc2V0U3RhdGUoKCkgewogICAgICAgIF9mYWlsZWQgPSB0cnVlOw==',
      'wellbeing stale failure guard',
    ),
    _Patch(
      'wellbeing',
      'ICAgIGlmIChvbGRXaWRnZXQucmVwb3NpdG9yeSAhPSB3aWRnZXQucmVwb3NpdG9yeSkgewogICAgICBfbG9hZCgpOwogICAgfQ==',
      'ICAgIGlmIChvbGRXaWRnZXQubW9vZEVuZXJneVN0b3JlICE9IHdpZGdldC5tb29kRW5lcmd5U3RvcmUpIHsKICAgICAgb2xkV2lkZ2V0Lm1vb2RFbmVyZ3lTdG9yZT8ucmVtb3ZlTGlzdGVuZXIoX29uTW9vZEVuZXJneUNoYW5nZWQpOwogICAgICB3aWRnZXQubW9vZEVuZXJneVN0b3JlPy5hZGRMaXN0ZW5lcihfb25Nb29kRW5lcmd5Q2hhbmdlZCk7CiAgICB9CiAgICBpZiAob2xkV2lkZ2V0LnJlcG9zaXRvcnkgIT0gd2lkZ2V0LnJlcG9zaXRvcnkgfHwKICAgICAgICBvbGRXaWRnZXQubW9vZEVuZXJneVN0b3JlICE9IHdpZGdldC5tb29kRW5lcmd5U3RvcmUpIHsKICAgICAgX2xvYWQoKTsKICAgIH0=',
      'wellbeing update listener',
    ),
    _Patch(
      'wellbeing',
      'ICAgICAgICAgIF9jaGFydChyZWNvcmRzKSwKICAgICAgICAgIGNvbnN0IFNpemVkQm94KGhlaWdodDogNiksCiAgICAgICAgICBfbWV0cmljU3dpdGNoKCks',
      'ICAgICAgICAgIGlmIChfcGVyaW9kID09IFdlbGxiZWluZ1BlcmlvZC50b2RheSkKICAgICAgICAgICAgX3RvZGF5RW50cmllcygpCiAgICAgICAgICBlbHNlIC4uLlsKICAgICAgICAgICAgX2NoYXJ0KHJlY29yZHMpLAogICAgICAgICAgICBjb25zdCBTaXplZEJveChoZWlnaHQ6IDYpLAogICAgICAgICAgICBfbWV0cmljU3dpdGNoKCksCiAgICAgICAgICBdLA==',
      'wellbeing today list not graph',
    ),
    _Patch(
      'wellbeing',
      'ICBXaWRnZXQgX3BlcmlvZFRhYnMoKSB7',
      'ICBXaWRnZXQgX3RvZGF5RW50cmllcygpIHsKICAgIGZpbmFsIG5vdyA9IERhdGVUaW1lLm5vdygpOwogICAgZmluYWwgc3RvcmUgPSB3aWRnZXQubW9vZEVuZXJneVN0b3JlOwogICAgZmluYWwgZW50cmllcyA9IHN0b3JlID09IG51bGwKICAgICAgICA/IF9hbGwKICAgICAgICAgICAgLndoZXJlKChyKSA9PiByLnJlY29yZGVkQXQgIT0gbnVsbCAmJgogICAgICAgICAgICAgICAgX3NhbWVEYXkoci5yZWNvcmRlZEF0IS50b0xvY2FsKCksIG5vdykpCiAgICAgICAgICAgIC5tYXAoKHIpID0+IE1vb2RFbmVyZ3lFbnRyeSgKICAgICAgICAgICAgICAgICAgcmVjb3JkZWRBdDogci5yZWNvcmRlZEF0IS50b0xvY2FsKCksCiAgICAgICAgICAgICAgICAgIG1vb2Q6IHIubW9vZCA/PyAwLAogICAgICAgICAgICAgICAgICBlbmVyZ3k6IHIuZW5lcmd5ID8/IDAsCiAgICAgICAgICAgICAgICApKQogICAgICAgICAgICAudG9MaXN0KCkKICAgICAgICA6IHN0b3JlLmVudHJpZXMKICAgICAgICAgICAgLndoZXJlKChlKSA9PiBfc2FtZURheShlLnJlY29yZGVkQXQudG9Mb2NhbCgpLCBub3cpKQogICAgICAgICAgICAudG9MaXN0KCk7CiAgICBlbnRyaWVzLnNvcnQoKGEsIGIpID0+IGIucmVjb3JkZWRBdC5jb21wYXJlVG8oYS5yZWNvcmRlZEF0KSk7CgogICAgcmV0dXJuIENvbnRhaW5lcigKICAgICAga2V5OiBjb25zdCBWYWx1ZUtleSgnd2VsbGJlaW5nX3RvZGF5X2VudHJpZXMnKSwKICAgICAgcGFkZGluZzogY29uc3QgRWRnZUluc2V0cy5mcm9tTFRSQigxNCwgMTQsIDE0LCAxMiksCiAgICAgIGRlY29yYXRpb246IEJveERlY29yYXRpb24oCiAgICAgICAgY29sb3I6IENvbG9ycy53aGl0ZSwKICAgICAgICBib3JkZXI6IEJvcmRlci5hbGwoY29sb3I6IF9ib3JkZXIpLAogICAgICAgIGJvcmRlclJhZGl1czogQm9yZGVyUmFkaXVzLmNpcmN1bGFyKDE4KSwKICAgICAgKSwKICAgICAgY2hpbGQ6IENvbHVtbigKICAgICAgICBjcm9zc0F4aXNBbGlnbm1lbnQ6IENyb3NzQXhpc0FsaWdubWVudC5zdHJldGNoLAogICAgICAgIGNoaWxkcmVuOiBbCiAgICAgICAgICBUZXh0KCdSZWdpc3Ryb3MgZGUgaG95JywKICAgICAgICAgICAgICBzdHlsZTogX3N0eWxlKDE0LCB3ZWlnaHQ6IEZvbnRXZWlnaHQudzYwMCkpLAogICAgICAgICAgY29uc3QgU2l6ZWRCb3goaGVpZ2h0OiA1KSwKICAgICAgICAgIFRleHQoJ0NhZGEgcmVnaXN0cm8gY29uc2VydmEgbGEgaG9yYSwgZWwgw6FuaW1vIHkgbGEgZW5lcmfDrWEuJywKICAgICAgICAgICAgICBzdHlsZTogX3N0eWxlKDEwLCBjb2xvcjogX211dGVkKSksCiAgICAgICAgICBjb25zdCBTaXplZEJveChoZWlnaHQ6IDEyKSwKICAgICAgICAgIGlmIChlbnRyaWVzLmlzRW1wdHkpCiAgICAgICAgICAgIFBhZGRpbmcoCiAgICAgICAgICAgICAgcGFkZGluZzogY29uc3QgRWRnZUluc2V0cy5zeW1tZXRyaWModmVydGljYWw6IDE2KSwKICAgICAgICAgICAgICBjaGlsZDogVGV4dCgnQcO6biBubyBoYXkgcmVnaXN0cm9zIGRlIMOhbmltbyB5IGVuZXJnw61hIGhveS4nLAogICAgICAgICAgICAgICAgICB0ZXh0QWxpZ246IFRleHRBbGlnbi5jZW50ZXIsCiAgICAgICAgICAgICAgICAgIHN0eWxlOiBfc3R5bGUoMTEsIGNvbG9yOiBfbXV0ZWQpKSwKICAgICAgICAgICAgKQogICAgICAgICAgZWxzZQogICAgICAgICAgICBmb3IgKHZhciBpID0gMDsgaSA8IGVudHJpZXMubGVuZ3RoOyBpKyspIC4uLlsKICAgICAgICAgICAgICBfdG9kYXlFbnRyeShlbnRyaWVzW2ldLCBpKSwKICAgICAgICAgICAgICBpZiAoaSArIDEgPCBlbnRyaWVzLmxlbmd0aCkgY29uc3QgU2l6ZWRCb3goaGVpZ2h0OiA4KSwKICAgICAgICAgICAgXSwKICAgICAgICBdLAogICAgICApLAogICAgKTsKICB9CgogIFdpZGdldCBfdG9kYXlFbnRyeShNb29kRW5lcmd5RW50cnkgZW50cnksIGludCBpbmRleCkgewogICAgZmluYWwgYXQgPSBlbnRyeS5yZWNvcmRlZEF0LnRvTG9jYWwoKTsKICAgIGZpbmFsIHRpbWUgPSAnJHthdC5ob3VyLnRvU3RyaW5nKCkucGFkTGVmdCgyLCAnMCcpfTonCiAgICAgICAgJyR7YXQubWludXRlLnRvU3RyaW5nKCkucGFkTGVmdCgyLCAnMCcpfSc7CgogICAgcmV0dXJuIENvbnRhaW5lcigKICAgICAga2V5OiBWYWx1ZUtleSgnd2VsbGJlaW5nX3RvZGF5X2VudHJ5XyRpbmRleCcpLAogICAgICBwYWRkaW5nOiBjb25zdCBFZGdlSW5zZXRzLmFsbCgxMiksCiAgICAgIGRlY29yYXRpb246IEJveERlY29yYXRpb24oCiAgICAgICAgY29sb3I6IGNvbnN0IENvbG9yKDB4RkZGN0ZBRjkpLAogICAgICAgIGJvcmRlclJhZGl1czogQm9yZGVyUmFkaXVzLmNpcmN1bGFyKDEyKSwKICAgICAgICBib3JkZXI6IEJvcmRlci5hbGwoY29sb3I6IGNvbnN0IENvbG9yKDB4RkZFNEU5RjApKSwKICAgICAgKSwKICAgICAgY2hpbGQ6IENvbHVtbigKICAgICAgICBjcm9zc0F4aXNBbGlnbm1lbnQ6IENyb3NzQXhpc0FsaWdubWVudC5zdHJldGNoLAogICAgICAgIGNoaWxkcmVuOiBbCiAgICAgICAgICBSb3coCiAgICAgICAgICAgIGNoaWxkcmVuOiBbCiAgICAgICAgICAgICAgY29uc3QgSWNvbihJY29ucy5zY2hlZHVsZV9vdXRsaW5lZCwgc2l6ZTogMTUsIGNvbG9yOiBfdGVhbCksCiAgICAgICAgICAgICAgY29uc3QgU2l6ZWRCb3god2lkdGg6IDUpLAogICAgICAgICAgICAgIFRleHQodGltZSwgc3R5bGU6IF9zdHlsZSgxMiwgd2VpZ2h0OiBGb250V2VpZ2h0Lnc2MDApKSwKICAgICAgICAgICAgXSwKICAgICAgICAgICksCiAgICAgICAgICBjb25zdCBTaXplZEJveChoZWlnaHQ6IDgpLAogICAgICAgICAgV3JhcCgKICAgICAgICAgICAgc3BhY2luZzogOCwKICAgICAgICAgICAgcnVuU3BhY2luZzogNywKICAgICAgICAgICAgY2hpbGRyZW46IFsKICAgICAgICAgICAgICBfZW50cnlWYWx1ZSgnw4FuaW1vJywgTW9vZEVuZXJneVN0b3JlLm1vb2RMYWJlbChlbnRyeS5tb29kKSwKICAgICAgICAgICAgICAgICAgY29uc3QgQ29sb3IoMHhGRkZGRjBGNyksIGNvbnN0IENvbG9yKDB4RkZCNjUzOEYpKSwKICAgICAgICAgICAgICBfZW50cnlWYWx1ZSgnRW5lcmfDrWEnLCBNb29kRW5lcmd5U3RvcmUuZW5lcmd5TGFiZWwoZW50cnkuZW5lcmd5KSwKICAgICAgICAgICAgICAgICAgY29uc3QgQ29sb3IoMHhGRkVBRjhGMiksIF90ZWFsKSwKICAgICAgICAgICAgXSwKICAgICAgICAgICksCiAgICAgICAgICBpZiAoZW50cnkubm90ZSAhPSBudWxsICYmIGVudHJ5Lm5vdGUhLmlzTm90RW1wdHkpIC4uLlsKICAgICAgICAgICAgY29uc3QgU2l6ZWRCb3goaGVpZ2h0OiA4KSwKICAgICAgICAgICAgVGV4dChlbnRyeS5ub3RlISwgc3R5bGU6IF9zdHlsZSgxMSwgY29sb3I6IF9tdXRlZCkpLAogICAgICAgICAgXSwKICAgICAgICBdLAogICAgICApLAogICAgKTsKICB9CgogIFdpZGdldCBfZW50cnlWYWx1ZShTdHJpbmcgdGl0bGUsIFN0cmluZyB2YWx1ZSwgQ29sb3IgYmFja2dyb3VuZCwgQ29sb3IgdG9uZSkgewogICAgcmV0dXJuIENvbnRhaW5lcigKICAgICAgcGFkZGluZzogY29uc3QgRWRnZUluc2V0cy5zeW1tZXRyaWMoaG9yaXpvbnRhbDogMTAsIHZlcnRpY2FsOiA3KSwKICAgICAgZGVjb3JhdGlvbjogQm94RGVjb3JhdGlvbigKICAgICAgICBjb2xvcjogYmFja2dyb3VuZCwKICAgICAgICBib3JkZXJSYWRpdXM6IEJvcmRlclJhZGl1cy5jaXJjdWxhcigxMSksCiAgICAgICksCiAgICAgIGNoaWxkOiBUZXh0KCckdGl0bGU6ICR2YWx1ZScsCiAgICAgICAgICBzdHlsZTogX3N0eWxlKDExLCB3ZWlnaHQ6IEZvbnRXZWlnaHQudzYwMCwgY29sb3I6IHRvbmUpKSwKICAgICk7CiAgfQoKICBXaWRnZXQgX3BlcmlvZFRhYnMoKSB7',
      'wellbeing records list and cards',
    ),
    _Patch(
      'wellbeing',
      'ICBkb3VibGU/IF9kYWlseVZhbHVlKERhdGVUaW1lIGRhdGUsIExpc3Q8V2VsbGJlaW5nUmVjb3JkPiByZWNvcmRzKSB7CiAgICBmaW5hbCBzYW1lRGF5ID0gcmVjb3Jkcw==',
      'ICBkb3VibGU/IF9kYWlseVZhbHVlKERhdGVUaW1lIGRhdGUsIExpc3Q8V2VsbGJlaW5nUmVjb3JkPiByZWNvcmRzKSB7CiAgICBmaW5hbCBwZXJzb25hbCA9IHdpZGdldC5tb29kRW5lcmd5U3RvcmU/LmVudHJpZXMKICAgICAgICAgICAgLndoZXJlKChlKSA9PiBfc2FtZURheShlLnJlY29yZGVkQXQudG9Mb2NhbCgpLCBkYXRlKSkKICAgICAgICAgICAgLm1hcCgoZSkgPT4gX21ldHJpYyA9PSBXZWxsYmVpbmdNZXRyaWMubW9vZCA/IGUubW9vZCA6IGUuZW5lcmd5KQogICAgICAgICAgICAudG9MaXN0KCkgPz8KICAgICAgICBjb25zdCA8aW50PltdOwogICAgaWYgKHBlcnNvbmFsLmlzTm90RW1wdHkpIHJldHVybiBfYXZlcmFnZShwZXJzb25hbCk7CgogICAgZmluYWwgc2FtZURheSA9IHJlY29yZHM=',
      'wellbeing weekly/monthly real values override demo',
    ),
    _Patch(
      'wellbeing_tests',
      'ICAgICAgYXdhaXQgdGVzdGVyLnRhcChmaW5kLmJ5S2V5KGNvbnN0IFZhbHVlS2V5KCd3ZWxsYmVpbmdfbWV0cmljX21vb2QnKSkpOwogICAgICBhd2FpdCB0ZXN0ZXIucHVtcEFuZFNldHRsZSgpOwogICAgICBleHBlY3Qoc29jaWFsUGF0dGVybiwgZmluZHNPbmVXaWRnZXQpOw==',
      'ICAgIGF3YWl0IHRlc3Rlci50YXAoZmluZC5ieUtleShjb25zdCBWYWx1ZUtleSgnd2VsbGJlaW5nX3BlcmlvZF8xJykpKTsKICAgIGF3YWl0IHRlc3Rlci5wdW1wQW5kU2V0dGxlKCk7CiAgICAgIGF3YWl0IHRlc3Rlci50YXAoZmluZC5ieUtleShjb25zdCBWYWx1ZUtleSgnd2VsbGJlaW5nX21ldHJpY19tb29kJykpKTsKICAgICAgYXdhaXQgdGVzdGVyLnB1bXBBbmRTZXR0bGUoKTsKICAgICAgZXhwZWN0KHNvY2lhbFBhdHRlcm4sIGZpbmRzT25lV2lkZ2V0KTs=',
      'wellbeing keep period selector test valid',
    ),
    _Patch(
      'wellbeing_tests',
      'ICB0ZXN0V2lkZ2V0cygnSG95IG11ZXN0cmEgbGFzIDI0IGhvcmFzIGVuIGVsIGVqZSBob3Jpem9udGFsJywgKHRlc3RlcikgYXN5bmMgew==',
      'ICB0ZXN0V2lkZ2V0cygnSG95IG11ZXN0cmEgbG9zIHJlZ2lzdHJvcyBpbmRpdmlkdWFsZXMsIG5vIGVsIGdyw6FmaWNvIGhvcmFyaW8nLCAodGVzdGVyKSBhc3luYyB7',
      'wellbeing today test name',
    ),
    _Patch(
      'wellbeing_tests',
      'ICAgIGV4cGVjdChmaW5kLnRleHQoJ0VzdGFkbyBkZSDDoW5pbW8gcG9yIGhvcmEnKSwgZmluZHNPbmVXaWRnZXQpOwogICAgZXhwZWN0KGZpbmQudGV4dCgnMDAnKSwgZmluZHNPbmVXaWRnZXQpOwogICAgZXhwZWN0KGZpbmQudGV4dCgnMTInKSwgZmluZHNPbmVXaWRnZXQpOwogICAgZXhwZWN0KGZpbmQudGV4dCgnMjMnKSwgZmluZHNPbmVXaWRnZXQpOw==',
      'ICAgIGV4cGVjdChmaW5kLmJ5S2V5KGNvbnN0IFZhbHVlS2V5KCd3ZWxsYmVpbmdfdG9kYXlfZW50cmllcycpKSwgZmluZHNPbmVXaWRnZXQpOwogICAgZXhwZWN0KGZpbmQudGV4dCgnUmVnaXN0cm9zIGRlIGhveScpLCBmaW5kc09uZVdpZGdldCk7CiAgICBleHBlY3QoZmluZC5ieUtleShjb25zdCBWYWx1ZUtleSgnd2VsbGJlaW5nX2NoYXJ0JykpLCBmaW5kc05vdGhpbmcpOw==',
      'wellbeing today expectation',
    ),
  ];
  for (final patch in patches) {
    final before = utf8.decode(base64Decode(patch.before64));
    final after = utf8.decode(base64Decode(patch.after64));
    final source = updated[patch.name]!;
    if (source.contains(after)) {
      stdout.writeln('Ya aplicado: ${patch.label}');
      continue;
    }
    // Camino exacto (la versión original del repositorio).
    if (source.split(before).length == 2) {
      updated[patch.name] = source.replaceFirst(before, after);
      stdout.writeln('Validado: ${patch.label}');
      continue;
    }

    // Camino tolerante a cambios inocuos de dart format y espacios.
    // Solo modifica si encuentra UNA coincidencia inequívoca.
    final pieces = before.trim().split(RegExp(r'\s+'));
    final expression = RegExp(pieces.map(RegExp.escape).join(r'\s+'));
    final matches = expression.allMatches(source).toList();
    if (matches.length == 1) {
      final match = matches.single;
      updated[patch.name] = source.replaceRange(match.start, match.end, after);
      stdout.writeln('Validado (formato flexible): ${patch.label}');
      continue;
    }

    // El constructor puede tener otros parámetros locales agregados.
    // En este caso es más seguro agregar SOLO la línea faltante.
    if (patch.label == 'wellbeing constructor') {
      if (source.contains('this.moodEnergyStore,')) {
        stdout.writeln('Ya aplicado: ${patch.label}');
        continue;
      }
      final anchor = RegExp(
        r'^([ \t]*)this\.onSelectSection,[ \t]*$',
        multiLine: true,
      );
      final found = anchor.allMatches(source).toList();
      if (found.length == 1) {
        final match = found.single;
        final indent = match.group(1)!;
        updated[patch.name] = source.replaceRange(
          match.end,
          match.end,
          '\n${indent}this.moodEnergyStore,',
        );
        stdout.writeln('Validado (constructor compatible): ${patch.label}');
        continue;
      }
    }
    stderr.writeln(
      'No se modificó ningún archivo. Marcador no encontrado '
      'o duplicado: ${patch.label}. '
      'No hay cambios parciales; revisa el constructor o comparte el archivo.',
    );
    exit(1);
  }
  for (final e in paths.entries) {
    if (updated[e.key] != original[e.key]) {
      File(e.value).writeAsStringSync(updated[e.key]!);
      stdout.writeln('Actualizado: ${e.value}');
    }
  }
  stdout.writeln(
    'Analítica y pruebas actualizadas. Ejecuta dart format y flutter test.',
  );
}
