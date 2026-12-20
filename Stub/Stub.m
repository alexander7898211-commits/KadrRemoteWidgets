// Link-only ABI for the private TV transport. Never distribute this placeholder.
int KadrStart(int argc, char **argv) { return 1; }
void KadrAct(int code, int steps, void (^completion)(int)) { completion(0); }
