// JavaScript для приложения "Система управления проектами"

document.addEventListener('DOMContentLoaded', function() {
    // Автоматическое скрытие alert сообщений через 5 секунд
    const alerts = document.querySelectorAll('.alert:not(.alert-info)');
    alerts.forEach(alert => {
        setTimeout(() => {
            const bsAlert = new bootstrap.Alert(alert);
            bsAlert.close();
        }, 5000);
    });

    // Подтверждение удаления
    const deleteButtons = document.querySelectorAll('[data-confirm-delete]');
    deleteButtons.forEach(button => {
        button.addEventListener('click', function(e) {
            if (!confirm('Вы уверены, что хотите удалить эту запись?')) {
                e.preventDefault();
                e.stopPropagation();
            }
        });
    });

    // Валидация дат (end_date >= start_date)
    const startDateInputs = document.querySelectorAll('input[name="start_date"]');
    const endDateInputs = document.querySelectorAll('input[name="end_date"]');

    startDateInputs.forEach((startInput, index) => {
        const endInput = endDateInputs[index];
        if (endInput) {
            startInput.addEventListener('change', function() {
                endInput.min = this.value;
            });
        }
    });

    // Динамическая фильтрация таблиц
    const searchInput = document.querySelector('#tableSearch');
    if (searchInput) {
        searchInput.addEventListener('keyup', function() {
            const searchTerm = this.value.toLowerCase();
            const tableRows = document.querySelectorAll('tbody tr');

            tableRows.forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(searchTerm) ? '' : 'none';
            });
        });
    }

    // Toast уведомления (если используются)
    const toastElList = [].slice.call(document.querySelectorAll('.toast'));
    const toastList = toastElList.map(function(toastEl) {
        return new bootstrap.Toast(toastEl);
    });
    toastList.forEach(toast => toast.show());

    // Выделение текущего пункта меню
    const currentPath = window.location.pathname;
    const navLinks = document.querySelectorAll('.navbar-nav .nav-link');

    navLinks.forEach(link => {
        if (link.getAttribute('href') === currentPath) {
            link.classList.add('active');
        }
    });

    // Форматирование чисел (бюджет)
    const numberInputs = document.querySelectorAll('input[type="number"]');
    numberInputs.forEach(input => {
        input.addEventListener('blur', function() {
            if (this.step === '0.01') {
                this.value = parseFloat(this.value).toFixed(2);
            }
        });
    });

    // Автозаполнение даты начала (сегодняшняя дата по умолчанию)
    const todayInputs = document.querySelectorAll('.auto-today');
    const today = new Date().toISOString().split('T')[0];
    todayInputs.forEach(input => {
        if (!input.value) {
            input.value = today;
        }
    });

    // Подсветка просроченных дат
    const deadlineCells = document.querySelectorAll('[data-deadline]');
    const now = new Date();

    deadlineCells.forEach(cell => {
        const deadline = new Date(cell.getAttribute('data-deadline'));
        if (deadline < now) {
            cell.classList.add('text-danger', 'fw-bold');
        }
    });

    // Копирование в буфер обмена
    const copyButtons = document.querySelectorAll('.btn-copy');
    copyButtons.forEach(button => {
        button.addEventListener('click', function() {
            const text = this.getAttribute('data-copy');
            navigator.clipboard.writeText(text).then(() => {
                // Показать временное уведомление
                const originalText = this.innerHTML;
                this.innerHTML = '<i class="bi bi-check"></i> Скопировано!';
                setTimeout(() => {
                    this.innerHTML = originalText;
                }, 2000);
            });
        });
    });

    // Плавная прокрутка к якорям
    const anchorLinks = document.querySelectorAll('a[href^="#"]');
    anchorLinks.forEach(link => {
        link.addEventListener('click', function(e) {
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                e.preventDefault();
                target.scrollIntoView({
                    behavior: 'smooth',
                    block: 'start'
                });
            }
        });
    });

    // Индикатор загрузки для форм
    const forms = document.querySelectorAll('form[method="POST"]');
    forms.forEach(form => {
        form.addEventListener('submit', function() {
            const submitButton = this.querySelector('button[type="submit"]');
            if (submitButton) {
                submitButton.disabled = true;
                const originalText = submitButton.innerHTML;
                submitButton.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Загрузка...';

                // Восстановить кнопку через 3 секунды на случай ошибки
                setTimeout(() => {
                    submitButton.disabled = false;
                    submitButton.innerHTML = originalText;
                }, 3000);
            }
        });
    });

    // Исправление проблем с модальными окнами
    const modalElements = document.querySelectorAll('.modal');

    modalElements.forEach(modalElement => {
        // Отслеживаем показ модального окна
        modalElement.addEventListener('shown.bs.modal', function(e) {
            console.log('Модальное окно открыто:', this.id);
            
            // Устанавливаем фокус на первое поле ввода
            const firstInput = this.querySelector('input:not([type="hidden"]), select, textarea');
            if (firstInput) {
                setTimeout(() => firstInput.focus(), 100);
            }
        });

        // Отслеживаем скрытие модального окна
        modalElement.addEventListener('hidden.bs.modal', function(e) {
            console.log('Модальное окно закрыто:', this.id);
            
            // Очищаем backdrop если остался
            setTimeout(() => {
                const backdrops = document.querySelectorAll('.modal-backdrop');
                const openModals = document.querySelectorAll('.modal.show');
                
                if (openModals.length === 0) {
                    backdrops.forEach(backdrop => backdrop.remove());
                    document.body.classList.remove('modal-open');
                    document.body.style.overflow = '';
                    document.body.style.paddingRight = '';
                }
            }, 100);
        });
    });

    // Гарантируем очистку всех backdrop при загрузке страницы
    window.addEventListener('load', function() {
        const backdrops = document.querySelectorAll('.modal-backdrop');
        backdrops.forEach(backdrop => backdrop.remove());
        document.body.classList.remove('modal-open');
        document.body.style.overflow = '';
        document.body.style.paddingRight = '';
    });
});

// Функция для форматирования чисел как валюты
function formatCurrency(amount) {
    return new Intl.NumberFormat('ru-RU', {
        style: 'currency',
        currency: 'RUB'
    }).format(amount);
}

// Функция для форматирования дат
function formatDate(dateString) {
    const options = { year: 'numeric', month: 'long', day: 'numeric' };
    return new Date(dateString).toLocaleDateString('ru-RU', options);
}

// Экспорт в CSV (если потребуется)
function exportTableToCSV(tableId, filename = 'export.csv') {
    const table = document.getElementById(tableId);
    if (!table) return;

    let csv = [];
    const rows = table.querySelectorAll('tr');

    rows.forEach(row => {
        const cols = row.querySelectorAll('td, th');
        const rowData = Array.from(cols).map(col => col.textContent.trim());
        csv.push(rowData.join(','));
    });

    const csvContent = csv.join('\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement('a');
    const url = URL.createObjectURL(blob);

    link.setAttribute('href', url);
    link.setAttribute('download', filename);
    link.style.display = 'none';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
}

console.log('📊 Система управления проектами загружена!');
