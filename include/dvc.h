#ifndef DVC_H
#define DVC_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define DVCS_ABI_VERSION 1

enum dvcs_status {
    DVCS_OK = 0,
    DVCS_INVALID_ARGUMENT = -1,
    DVCS_ENGINE_ERROR = -2,
    DVCS_CALLBACK_ERROR = -3
};

enum dvcs_script_result {
    DVCS_SCR_OK = 0,
    DVCS_SCR_ERROEXEC = 1,
    DVCS_SCR_SEMARQUIVO = 2,
    DVCS_SCR_ROTULOINVALIDO = 3,
    DVCS_SCR_ERROSINTAXE = 4
};

/*
 * Use one thread per process. The console and interpreter share DOSVOX state.
 * Initialize speech with sintInic before using speech.
 *
 * Text arguments are NUL-terminated UTF-8. On success, char ** outputs are
 * owned by the caller and must be released with dvcs_free. Output parameters
 * are only valid on success. Booleans use 0 and 1; key bytes may be NUL.
 */
int32_t dvcs_abi_version(void);
const char *dvcs_last_error(void); /* Borrowed until the next operation. */
void dvcs_free(void *memory);

/*
 * A callback runs synchronously. Return 0 and optionally set *resposta to
 * UTF-8 (NULL means empty). Keep the buffer valid until the next callback
 * or until the script returns. Return nonzero to report DVCS_CALLBACK_ERROR.
 * Do not re-enter the DVCS API from the callback.
 */
typedef int32_t (*dvcs_script_callback)(const char *mensagem, void *contexto,
                                       const char **resposta);

/* dvarq */
int32_t obtemNomeArq(int32_t altura, char **texto);

/* dvcrt */
int32_t keyPressed(int32_t *pressionada);
int32_t readKey(uint8_t *tecla);
int32_t whereX(int32_t *x);
int32_t whereY(int32_t *y);
int32_t clrScr(void);
int32_t clrEol(void);
int32_t textColor(int32_t cor);
int32_t textBackground(int32_t cor);
int32_t setWindowTitle(const char *titulo);
int32_t goToXY(int32_t x, int32_t y);
int32_t readln(char **texto);
int32_t writeln(const char *texto);
int32_t write(const char *texto);
int32_t screenSize(int32_t *largura, int32_t *altura);

/* dvhora */
int32_t falaDia(void);
int32_t falaHora(void);

/* dvwin */
int32_t sintReadln(char **texto);
int32_t sintWrite(const char *texto);
int32_t sintWriteln(const char *texto);
int32_t sintFalando(int32_t *falando);
int32_t sintSoletra(const char *texto);
int32_t sintSom(const char *arquivo);
int32_t sintPara(void);
int32_t sintCut(void);
int32_t sintBip(void);
int32_t sintClek(void);
int32_t sintAmbiente(const char *secao, const char *item, char **valor);
int32_t sintReadKey(uint8_t *tecla);
int32_t sintInic(int32_t velocidade, const char *dir_sons);
int32_t sintFim(void);
int32_t existeArqSom(const char *arquivo, int32_t *existe);
int32_t sintReinic(int32_t velocidade, int32_t usa_sapi, int32_t tipo, int32_t voz,
                   int32_t velocidade_sapi, int32_t tom);
int32_t Sintetiza(const char *texto);
int32_t executaArquivo(const char *arquivo);
int32_t sintEdita(const char *campo, int32_t x, int32_t y, int32_t tamanho, int32_t altera,
                  char **texto, uint8_t *tecla);
int32_t waitMessage(void);
int32_t sintSenha(char **texto);
int32_t sintGravaAmbiente(const char *secao, const char *item, const char *valor);
int32_t sintRemoveAmbiente(const char *secao, const char *item);
int32_t SAPIPresente(int32_t *presente);
int32_t leitorDeTela(void);
/* configurar == NULL queries the setting; ativada may be NULL when setting. */
int32_t sintFalapont(const int32_t *configurar, int32_t *ativada);
/* teclas points to a buffer of at least two bytes. */
int32_t dvcsLeTecla(int32_t falar, uint8_t *teclas, int32_t *tamanho);

/* dvform */
int32_t popupMenuCria(int32_t x, int32_t y, int32_t tamanho, int32_t opcoes_visiveis,
                      int32_t cor_fundo);
int32_t popupMenuAdiciona(const char *som, const char *nome);
int32_t popupMenuSeleciona(int32_t *opcao);
int32_t formCria(void);
int32_t formCampo(const char *som, const char *nome, const char *padrao, int32_t tamanho);
int32_t formEdita(int32_t altera, uint8_t *tecla);
int32_t formContagem(int32_t *contagem);
int32_t formValor(int32_t indice, char **nome, char **valor);

/* dvscript */
int32_t scriptCalculaExpressao(const char *expressao, char **texto);
int32_t executaScript(const char *arquivo, const char *rotulo, dvcs_script_callback callback,
                      void *contexto, int32_t *numero_linha, char **ultima_linha,
                      int32_t *resultado_script);
int32_t dvcsExecutaScript(const char *arquivo, dvcs_script_callback callback, void *contexto,
                          int32_t *numero_linha, char **ultima_linha, int32_t *resultado_script);

#ifdef __cplusplus
}
#endif

#endif
